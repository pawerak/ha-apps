# AirTrail

## Requirements

- Home Assistant OS on a 64-bit machine (amd64 or aarch64).
- A running PostgreSQL app, version 13 or newer, e.g. Postgres from the alexbelgium repository.
- About 600 MB of free RAM for the first start, much less after that.

## First start

1. In the "Configuration" tab, enter:
   - `origin`: the address you will use to open AirTrail, e.g. `http://HA-ADDRESS:8300`,
   - `database_password`: a new password used only by AirTrail,
   - `postgres_admin_password`: the administrator password from the PostgreSQL app configuration (optional settings are hidden behind a switch).
2. Start the app. It creates the `airtrail` user and database. It does not change other databases.
3. Open AirTrail and create the first account. This is the owner account.
4. Remove `postgres_admin_password` from the configuration. It is no longer needed.

## Access

AirTrail runs on its own port (8300 by default) and not inside Home Assistant, because it does not support an address with a subpath. If you change the port, update `origin` too.

## Backup

- Flights, accounts and settings are in the database, so they are part of the **PostgreSQL app** backup.
- Uploaded airline icons are part of the AirTrail app backup.

A full restore needs both backups. Uninstalling AirTrail does not delete the database.

## Updating

Back up the PostgreSQL app before updating, because a new version may change the database structure.

## Troubleshooting

- **"Cross-site" error when signing in:** `origin` differs from the address in the browser.
- **The app does not start:** the reason is in the "Log" tab, in the line starting with `[dodatek] BŁĄD` (log messages are in Polish).
