import { readFileSync } from 'node:fs';
import { setTimeout as sleep } from 'node:timers/promises';
import pg from 'pg';

const WAIT_MS = 120_000;
const RETRY_MS = 3_000;

// PostgreSQL error codes: https://www.postgresql.org/docs/current/errcodes-appendix.html
const WRONG_LOGIN = ['28P01', '28000'];
const NO_DATABASE = '3D000';
const STARTING_UP = '57P03';
const NETWORK = ['ECONNREFUSED', 'ENOTFOUND', 'EAI_AGAIN', 'ETIMEDOUT', 'EHOSTUNREACH', 'ECONNRESET'];

const log = (message) => console.error(`[app] ${message}`);
const fail = (message) => {
  log(`ERROR: ${message}`);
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

/** Connects to the database, waiting while the PostgreSQL server is still starting. */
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
        fail(`cannot connect to PostgreSQL (${host}:${port}): ${err.message || err.code}`);
      }
      log('Waiting for PostgreSQL...');
      await sleep(RETRY_MS);
    }
  }
}

async function createDatabase() {
  let admin;
  try {
    admin = await connect({ user: adminUser, password: adminPassword, database: 'postgres' });
  } catch (err) {
    fail(`PostgreSQL administrator login ("${adminUser}") failed: ${err.message}`);
  }
  const role = admin.escapeIdentifier(user);
  const db = admin.escapeIdentifier(database);
  try {
    const roles = await admin.query('SELECT 1 FROM pg_roles WHERE rolname = $1', [user]);
    if (roles.rowCount === 0) {
      await admin.query(`CREATE ROLE ${role} LOGIN PASSWORD ${admin.escapeLiteral(password)}`);
      log(`Created database user "${user}".`);
    }
    const databases = await admin.query('SELECT 1 FROM pg_database WHERE datname = $1', [database]);
    if (databases.rowCount === 0) {
      await admin.query(`CREATE DATABASE ${db} OWNER ${role}`);
      log(`Created database "${database}".`);
    }
  } catch (err) {
    fail(`could not create the database: ${err.message}`);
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
      `cannot open database "${database}" as "${user}" (${err.message}). ` +
        'On first start, set postgres_admin_password and the app will create the database.',
    );
  }
  await createDatabase();
  try {
    await canLogIn();
  } catch (again) {
    // An existing user's password is deliberately left unchanged.
    fail(`the database exists, but signing in as "${user}" fails: ${again.message}. Check database_password.`);
  }
}
log('Database connection works.');
if (adminPassword) {
  log('The database is ready. You can remove postgres_admin_password from the app configuration.');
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
