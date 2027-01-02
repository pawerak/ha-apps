# ha-apps

A repository of apps (add-ons) for Home Assistant.

[![Add this repository to Home Assistant](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Fpawerak%2Fha-apps)

| App | What it does | Architectures | Port |
|---|---|---|---|
| [AirTrail](airtrail/) | Personal flight history with a map and statistics | amd64, aarch64 | 8300 |
| [Actual Card Spending](actual-card-spending/) | Monthly card spending per account from Actual Budget, as sensors | amd64, aarch64 | none |

## AirTrail

[AirTrail](https://github.com/johanohly/AirTrail) stores your flights in your own database and shows them on a world map.

![AirTrail preview](https://raw.githubusercontent.com/johanohly/AirTrail/v3.17.0/static/showcase/toggle.png)

- A map of all your flights, a flight list and statistics.
- Import from MyFlightradar24, App in the Air, TripIt, Flighty, OpenFlights and others.
- Separate accounts for several people, light and dark theme.
- Flights in Home Assistant through a separate [integration](#flights-in-home-assistant).

### Requirements

- Home Assistant OS on a 64-bit machine (amd64 or aarch64).
- A running PostgreSQL app, version 13 or newer, e.g. Postgres from the [alexbelgium repository](https://github.com/alexbelgium/hassio-addons).
- About 600 MB of free RAM for the first start. After that the app uses much less.

### Quick installation

1. Click the "Add app repository" button at the top of this page. You can also go to Settings → Apps → app store → three-dot menu → Repositories and paste `https://github.com/pawerak/ha-apps`.
2. Find **AirTrail** in the store and click "Install".
3. In the "Configuration" tab, turn on showing optional settings and fill in:

   | Field | What to enter |
   |---|---|
   | AirTrail address (`origin`) | The address you will use to open AirTrail, e.g. `http://HA-ADDRESS:8300` |
   | AirTrail database password (`database_password`) | A new password used only by AirTrail |
   | PostgreSQL administrator password (`postgres_admin_password`) | The password from the PostgreSQL app configuration, needed only the first time |

4. Start the app. It creates a separate database for AirTrail.
5. Open the address you entered and create the first account. It becomes the owner account.
6. Remove the PostgreSQL administrator password from the AirTrail configuration.

The full guide, including backups and troubleshooting, is in the [app documentation](airtrail/DOCS.md).

### Flights in Home Assistant

The [hass-airtrail](https://github.com/owenvoke/hass-airtrail) integration adds sensors (such as next flight, number of flights and distance), a calendar and a dashboard card. Install it separately, as a custom repository in the Home Assistant Marketplace (HACS on 2026.10 and older). It asks for the AirTrail address and an API key from Settings → Security.

## Actual Card Spending

Adds up tagged card payments from [Actual Budget](https://actualbudget.org) and shows them as one sensor per account. Setup is described in the [app documentation](actual-card-spending/DOCS.md).

## Updates

When a new version appears in this repository, Home Assistant shows an "Update" button. Back up the PostgreSQL app before updating AirTrail, because that is where your flights are stored.

A daily [workflow](.github/workflows/airtrail-release-check.yaml) looks for new AirTrail releases. It bumps the version, checks that the app starts on a database from the previous version, and opens a pull request. The change reaches Home Assistant only after the pull request is merged.

## Issues

Report problems with installing or starting the app [here](https://github.com/pawerak/ha-apps/issues), and problems with AirTrail itself to the [AirTrail authors](https://github.com/johanohly/AirTrail/issues).

## License

The AirTrail app uses the official image and logo of the AirTrail project, which is released under the GPL-3.0 license. Both apps are unofficial and not affiliated with the authors of AirTrail or Actual Budget.
