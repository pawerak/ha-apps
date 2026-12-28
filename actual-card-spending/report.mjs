// Reads tagged transactions from Actual Budget and publishes one sensor per account over MQTT.
// It never calls an Actual API method that changes the budget.
import { mkdirSync, readFileSync } from 'node:fs';
import * as actual from '@actual-app/api';
import mqtt from 'mqtt';
import { hasTag, monthStarts, summarize, summarizeIncome } from './summary.mjs';

const options = JSON.parse(readFileSync('/data/options.json', 'utf8'));
const now = new Date();

async function readAccounts() {
  const dataDir = '/data/actual';
  mkdirSync(dataDir, { recursive: true });
  await actual.init({
    dataDir,
    serverURL: options.server_url,
    sessionToken: options.api_key,
    verbose: false,
  });
  try {
    await actual.downloadBudget(
      options.sync_id,
      options.encryption_password ? { password: options.encryption_password } : undefined,
    );

    // "none" returns a split transaction once, with its full amount and the bank's notes.
    const query = (filter) =>
      actual.q('transactions').filter(filter).options({ splits: 'none' });
    const run = async (q) => (await actual.aqlQuery(q)).data;

    const { previous } = monthStarts(now);
    const accounts = [];
    for (const account of await actual.getAccounts()) {
      if (account.closed) continue;
      const withTag = await run(
        query({ account: account.id, notes: { $like: `%${options.tag}%` } }).select([
          'date',
          'amount',
          'notes',
        ]),
      );
      const tagged = withTag.filter((t) => hasTag(t.notes, options.tag));
      // Accounts without a single tagged payment have no card to watch.
      if (tagged.length === 0) continue;

      const [latest] = await run(
        query({ account: account.id }).orderBy({ date: 'desc' }).limit(1).select('date'),
      );
      const incoming = await run(
        query({ account: account.id, amount: { $gt: 0 }, date: { $gte: previous } }).select([
          'date',
          'amount',
          'notes',
          'starting_balance_flag',
        ]),
      );
      accounts.push({
        id: account.id,
        name: account.name,
        summary: {
          ...summarize(tagged.filter((t) => t.date >= previous), now),
          ...summarizeIncome(incoming, options.tag, now),
          last_transaction: latest.date,
        },
      });
    }
    return accounts;
  } finally {
    await actual.shutdown();
  }
}

async function mqttSettings() {
  const response = await fetch('http://supervisor/services/mqtt', {
    headers: { Authorization: `Bearer ${process.env.SUPERVISOR_TOKEN}` },
  });
  if (!response.ok) throw new Error(`MQTT is not available (HTTP ${response.status})`);
  return (await response.json()).data;
}

async function publish(accounts) {
  const { host, port, username, password, ssl } = await mqttSettings();
  const client = await mqtt.connectAsync(`${ssl ? 'mqtts' : 'mqtt'}://${host}:${port}`, {
    username,
    password,
    connectTimeout: 10_000,
    reconnectPeriod: 0,
  });
  const send = (topic, payload) =>
    client.publishAsync(topic, JSON.stringify(payload), { qos: 1, retain: true });
  try {
    for (const { id, name, summary } of accounts) {
      const uniqueId = `actual_card_spending_${id.replaceAll('-', '')}`;
      const topic = `actual_card_spending/${id}`;
      await send(`homeassistant/sensor/${uniqueId}/config`, {
        name,
        unique_id: uniqueId,
        state_topic: topic,
        value_template: '{{ value_json.spent }}',
        json_attributes_topic: topic,
        unit_of_measurement: options.currency,
        device_class: 'monetary',
        suggested_display_precision: 2,
        icon: 'mdi:credit-card-check',
        // Without fresh reports the sensor becomes unavailable instead of showing old data.
        expire_after: options.interval_minutes * 60 * 3,
        device: {
          identifiers: ['actual_card_spending'],
          name: 'Actual Card Spending',
        },
      });
      await send(topic, summary);
    }
  } finally {
    await client.endAsync();
  }
}

try {
  const accounts = await readAccounts();
  if (accounts.length === 0) {
    console.log(`[app] No open account has a transaction tagged ${options.tag}`);
  } else {
    await publish(accounts);
    // Amounts and account names stay out of the log.
    console.log(`[app] Updated accounts: ${accounts.length}`);
  }
  process.exit(0);
} catch (error) {
  console.error(`[app] ERROR: ${error?.message ?? error}`);
  process.exit(1);
}
