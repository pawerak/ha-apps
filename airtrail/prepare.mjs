import { readFileSync } from 'node:fs';
import { setTimeout as sleep } from 'node:timers/promises';
import pg from 'pg';

const WAIT_MS = 120_000;
const RETRY_MS = 3_000;

// Kody PostgreSQL: https://www.postgresql.org/docs/current/errcodes-appendix.html
const WRONG_LOGIN = ['28P01', '28000'];
const NO_DATABASE = '3D000';
const STARTING_UP = '57P03';
const NETWORK = ['ECONNREFUSED', 'ENOTFOUND', 'EAI_AGAIN', 'ETIMEDOUT', 'EHOSTUNREACH', 'ECONNRESET'];

const log = (message) => console.error(`[dodatek] ${message}`);
const fail = (message) => {
  log(`BŁĄD: ${message}`);
  process.exit(1);
};

const options = JSON.parse(readFileSync('/data/options.json', 'utf8'));
const host = options.database_host;
const port = options.database_port;
const database = options.database_name;
const user = options.database_user;
const password = options.database_password;
const adminPassword = options.postgres_admin_password;
const adminUser = options.postgres_admin_user || 'postgres';

const isStarting = (err) =>
  err.code === STARTING_UP ||
  NETWORK.includes(err.code) ||
  /timeout|terminated/i.test(err.message);

/** Łączy się z bazą i czeka, jeśli serwer PostgreSQL dopiero startuje. */
async function connect(config) {
  const deadline = Date.now() + WAIT_MS;
  for (;;) {
    const client = new pg.Client({ host, port, connectionTimeoutMillis: 5_000, ...config });
    client.on('error', () => {});
    try {
      await client.connect();
      return client;
    } catch (err) {
      await client.end().catch(() => {});
      if (!isStarting(err)) throw err;
      if (Date.now() > deadline) {
        fail(`brak połączenia z PostgreSQL (${host}:${port}): ${err.message || err.code}`);
      }
      log('Czekam na PostgreSQL...');
      await sleep(RETRY_MS);
    }
  }
}

async function createDatabase() {
  let admin;
  try {
    admin = await connect({ user: adminUser, password: adminPassword, database: 'postgres' });
  } catch (err) {
    fail(`logowanie administratora PostgreSQL („${adminUser}”) nie powiodło się: ${err.message}`);
  }
  const role = admin.escapeIdentifier(user);
  const db = admin.escapeIdentifier(database);
  try {
    const roles = await admin.query('SELECT 1 FROM pg_roles WHERE rolname = $1', [user]);
    if (roles.rowCount === 0) {
      await admin.query(`CREATE ROLE ${role} LOGIN PASSWORD ${admin.escapeLiteral(password)}`);
      log(`Utworzono użytkownika bazy „${user}”.`);
    }
    const databases = await admin.query('SELECT 1 FROM pg_database WHERE datname = $1', [database]);
    if (databases.rowCount === 0) {
      await admin.query(`CREATE DATABASE ${db} OWNER ${role}`);
      log(`Utworzono bazę „${database}”.`);
    }
  } catch (err) {
    fail(`nie udało się utworzyć bazy: ${err.message}`);
  } finally {
    await admin.end();
  }
}

const canLogIn = async () => {
  const client = await connect({ user, password, database });
  await client.end();
};

try {
  await canLogIn();
} catch (err) {
  if (![...WRONG_LOGIN, NO_DATABASE].includes(err.code)) fail(err.message);
  if (!adminPassword) {
    fail(
      `nie mogę otworzyć bazy „${database}” jako „${user}” (${err.message}). ` +
        'Przy pierwszym uruchomieniu wpisz postgres_admin_password, a dodatek sam założy bazę.',
    );
  }
  await createDatabase();
  try {
    await canLogIn();
  } catch (again) {
    // Istniejącemu użytkownikowi celowo nie zmieniamy hasła.
    fail(`baza istnieje, ale logowanie jako „${user}” nie działa: ${again.message}. Sprawdź database_password.`);
  }
}
log('Połączenie z bazą działa.');
if (adminPassword) {
  log('Baza jest gotowa. Możesz usunąć postgres_admin_password z konfiguracji dodatku.');
}

const enc = encodeURIComponent;
const env = {
  ORIGIN: options.origin,
  DB_URL: `postgres://${enc(user)}:${enc(password)}@${host}:${port}/${enc(database)}`,
  UPLOAD_LOCATION: '/data/uploads',
};
if (options.aerodatabox_key) env.INTEGRATIONS_AERO_DATA_BOX_KEY = options.aerodatabox_key;

const quote = (value) => `'${String(value).replaceAll("'", `'\\''`)}'`;
for (const [name, value] of Object.entries(env)) console.log(`export ${name}=${quote(value)}`);
