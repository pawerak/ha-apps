import assert from 'node:assert/strict';
import { test } from 'node:test';
import { hasTag, monthStarts, summarize, summarizeIncome } from './summary.mjs';

test('month boundaries across the new year', () => {
  assert.deepEqual(monthStarts(new Date(2027, 0, 1, 0, 5)), {
    previous: '2026-12-01',
    current: '2027-01-01',
    next: '2027-02-01',
  });
});

test('matches the whole tag only', () => {
  assert.ok(hasTag('Sklep #karta', '#karta'));
  assert.ok(hasTag('Sklep#karta', '#karta'));
  assert.ok(hasTag('#karta#karta', '#karta'));
  assert.ok(!hasTag('Sklep #karta-2', '#karta'));
  assert.ok(!hasTag('karta', '#karta'));
  assert.ok(!hasTag(null, '#karta'));
});

test('sums payments, ignores refunds and splits months', () => {
  const result = summarize(
    [
      { date: '2026-11-30', amount: -99900 },
      { date: '2026-12-01', amount: -10010 },
      { date: '2026-12-31', amount: -5020 },
      { date: '2027-01-01', amount: -20 },
      { date: '2027-01-02', amount: -10 },
      { date: '2027-01-03', amount: 5 },
      { date: '2027-02-01', amount: -77700 },
    ],
    new Date(2027, 0, 15),
  );
  assert.deepEqual(result, {
    month: '2027-01',
    spent: 0.3,
    payments: 2,
    previous_month_spent: 150.3,
    previous_month_payments: 2,
  });
});

test('sums income without the opening balance and card refunds', () => {
  const result = summarizeIncome(
    [
      { date: '2026-12-01', amount: 500000, starting_balance_flag: true },
      { date: '2026-12-31', amount: 20050 },
      { date: '2027-01-01', amount: 900010, starting_balance_flag: false, notes: null },
      { date: '2027-01-31', amount: 100020, notes: 'Przelew' },
      { date: '2027-01-10', amount: 7000, notes: 'Zwrot #karta' },
      { date: '2027-01-11', amount: -3000 },
      { date: '2027-02-01', amount: 88800 },
    ],
    '#karta',
    new Date(2027, 0, 15),
  );
  assert.deepEqual(result, { income: 10000.3, previous_month_income: 200.5 });
});

test('no transactions', () => {
  assert.equal(summarize([], new Date(2027, 0, 15)).spent, 0);
});
