// Pure calculations, without Actual or MQTT. Amounts are in cents, as in Actual.

const pad = (n) => String(n).padStart(2, '0');

/** First days of the previous, current and next month in local time. */
export function monthStarts(now) {
  const first = (offset) => {
    const d = new Date(now.getFullYear(), now.getMonth() + offset, 1);
    return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-01`;
  };
  return { previous: first(-1), current: first(0), next: first(1) };
}

/** True if the notes contain exactly this tag: "#karta" does not match "#karta-2". */
export function hasTag(notes, tag) {
  return (notes ?? '').split(/(?=#)|\s+/).includes(tag);
}

/** Counts only money going out (negative amounts), so refunds change nothing. */
function total(transactions, from, to) {
  const payments = transactions.filter((t) => t.amount < 0 && t.date >= from && t.date < to);
  const cents = payments.reduce((sum, t) => sum - t.amount, 0);
  return { spent: cents / 100, payments: payments.length };
}

/** Money coming in. The opening balance of an account and card refunds are not income. */
function income(transactions, tag, from, to) {
  const cents = transactions
    .filter((t) => t.amount > 0 && t.date >= from && t.date < to)
    .filter((t) => !t.starting_balance_flag && !hasTag(t.notes, tag))
    .reduce((sum, t) => sum + t.amount, 0);
  return cents / 100;
}

/** `transactions`: all transactions of one account since the start of the previous month. */
export function summarizeIncome(transactions, tag, now) {
  const { previous, current, next } = monthStarts(now);
  return {
    income: income(transactions, tag, current, next),
    previous_month_income: income(transactions, tag, previous, current),
  };
}

/** `tagged`: tagged transactions of one account since the start of the previous month. */
export function summarize(tagged, now) {
  const { previous, current, next } = monthStarts(now);
  const thisMonth = total(tagged, current, next);
  const lastMonth = total(tagged, previous, current);
  return {
    month: current.slice(0, 7),
    spent: thisMonth.spent,
    payments: thisMonth.payments,
    previous_month_spent: lastMonth.spent,
    previous_month_payments: lastMonth.payments,
  };
}
