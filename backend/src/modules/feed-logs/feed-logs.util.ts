import { Money } from '../../common/money/money.js';

/** One day's or one week's feed total (kg, exact 2-place decimal string). */
export interface FeedTotal {
  /** `YYYY-MM-DD` for a day; the Monday of the week (`YYYY-MM-DD`) for a week. */
  period: string;
  totalKg: string;
  entries: number;
}

const isoDay = (date: Date) => date.toISOString().slice(0, 10);

/** Monday (UTC) of the week [date] falls in, as `YYYY-MM-DD`. */
export function weekStart(date: Date): string {
  const d = new Date(Date.UTC(date.getUTCFullYear(), date.getUTCMonth(), date.getUTCDate()));
  const dayFromMonday = (d.getUTCDay() + 6) % 7;
  d.setUTCDate(d.getUTCDate() - dayFromMonday);
  return isoDay(d);
}

/**
 * Feed used per day or per week, newest period first. Quantities are summed
 * as exact decimals (CLAUDE.md §3), never floats.
 */
export function feedTotals(rows: { logDate: Date; quantityKg: { toString(): string } }[], by: 'day' | 'week'): FeedTotal[] {
  const groups = new Map<string, { sum: Money; entries: number }>();
  for (const row of rows) {
    const key = by === 'day' ? isoDay(row.logDate) : weekStart(row.logDate);
    const group = groups.get(key) ?? { sum: Money.zero(), entries: 0 };
    group.sum = group.sum.add(Money.from(row.quantityKg.toString()));
    group.entries += 1;
    groups.set(key, group);
  }
  return [...groups.entries()]
    .sort(([a], [b]) => (a < b ? 1 : a > b ? -1 : 0))
    .map(([period, { sum, entries }]) => ({ period, totalKg: sum.toFixed(2), entries }));
}
