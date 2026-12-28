# Actual Card Spending

## Requirements

- Actual Budget 26.12.0 or newer, because the app signs in with an API key.
- The Mosquitto broker app and the MQTT integration in Home Assistant.
- Card payments tagged in the transaction notes, e.g. `#karta`. A rule in Actual can add the tag during import: condition "notes contains ...", action "append to notes".

## First start

1. In Actual, open Settings → General → Security → API keys and create a key for the budget you want to read. Do not give it extra permissions. The key is shown only once.
2. In Settings → Show advanced settings, copy the Sync ID.
3. Enter both in the "Configuration" tab, check the tag and the currency, and start the app.
4. The log should say `Updated accounts: ...`. The sensors appear in the MQTT integration, in the "Actual Card Spending" device.

## Sensors

Every open account with at least one tagged transaction gets a sensor. Its state is the amount spent by card in the current month. Attributes:

| Attribute | Meaning |
|---|---|
| `month` | The month the state refers to |
| `payments` | Number of card payments in this month |
| `previous_month_spent`, `previous_month_payments` | The same for the previous month, handy for checking against the bank |
| `income` | Money that came into the account in this month |
| `previous_month_income` | The same for the previous month |
| `last_transaction` | Date of the newest transaction in the account, so you can see how fresh the data is |

- Only money going out counts as card spending. Refunds and other incoming transactions are ignored, even when tagged.
- Income is every incoming transaction, tagged or not, including transfers from your other accounts. The opening balance and refunds with the card tag are left out. Banks define income in different ways, so check the terms of your account.
- Dates are the ones stored in Actual. A bank may count a payment on a different day.
- Only the exact tag counts: `#karta` does not include `#karta-2`.
- If no report succeeds for three intervals, the sensors become unavailable.

## Privacy

The app only reads the budget and does not change it. Actual has no read-only keys, though, so keep the key secret. You can revoke it in Actual at any time. Amounts and account names go to your MQTT broker and are not written to the log.

The app keeps a copy of the budget in its data folder, which is part of its backup.

## Updating

The app uses the Actual library in the version given before the dash in the app version. After a larger Actual update, the log may report that the budget needs a newer version. The sensors then become unavailable until this app is updated too.

## Troubleshooting

The reason is in the "Log" tab, in the line starting with `[app] ERROR`:

- **invalid or expired session token:** the API key is wrong or was revoked.
- **Budget ... not found:** the Sync ID is wrong, or the key was created for another budget.
- **server offline or unreachable:** Actual is not running, or the address is wrong.
- **MQTT is not available (HTTP 400):** the Mosquitto broker has not registered itself with Home Assistant. Restart the Mosquitto app, then this app.
