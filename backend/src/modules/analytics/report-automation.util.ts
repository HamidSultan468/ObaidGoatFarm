import type { WorkspaceRole } from '@prisma/client';
import { AUDIT_VIEWERS, FARM_REPORT_VIEWERS, FINANCE_VIEWERS } from '../../common/roles/record-roles.js';
import { formatCell, type Cell, type ReportDocument, type ReportSection } from './report-table.js';

/** Who may open each report (server-side, per request). */
export const REPORT_ACCESS: Record<string, WorkspaceRole[]> = {
  'financial-summary': FINANCE_VIEWERS,
  'balance-sheet': FINANCE_VIEWERS,
  'trial-balance': FINANCE_VIEWERS,
  land: FINANCE_VIEWERS,
  'farm-performance': FARM_REPORT_VIEWERS,
  'animal-growth': FARM_REPORT_VIEWERS,
  'audit-log': AUDIT_VIEWERS,
  operations: AUDIT_VIEWERS,
};

export const REPORT_FORMATS = ['csv', 'xlsx', 'pdf'] as const;
export type ReportFormat = (typeof REPORT_FORMATS)[number];

export const MIME_TYPES: Record<ReportFormat, string> = {
  csv: 'text/csv; charset=utf-8',
  xlsx: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  pdf: 'application/pdf',
};

export const canOpenReport = (report: string, role: WorkspaceRole) => REPORT_ACCESS[report]?.includes(role) ?? false;

// ---------------------------------------------------------------------------
// Charts (D077): one chart per report, built from the same document the
// tables and exports use, so it always shows the same real figures.
// ---------------------------------------------------------------------------

export interface ChartSeries {
  key: string;
  label: string;
  /** Exact decimal strings (money with 2 places) or whole numbers as text. */
  values: string[];
}

export interface ReportChart {
  title: string;
  labels: string[];
  series: ChartSeries[];
}

const MAX_BARS = 10;

const numeric = (value: Cell) => {
  if (value === null || value === undefined || value === '') return 0;
  const n = Number(value);
  return Number.isFinite(n) ? n : 0;
};

/** Bars for [valueKeys] of a section's rows, labelled by [labelKey]; the largest first, at most 10. */
function sectionChart(section: ReportSection | undefined, labelKey: string, valueKeys: string[]): ReportChart | null {
  if (!section || section.rows.length === 0) return null;
  const columns = valueKeys.map((key) => section.columns.find((c) => c.key === key)).filter((c) => c !== undefined);
  if (columns.length === 0) return null;
  const size = (row: Record<string, Cell>) => Math.max(...columns.map((c) => Math.abs(numeric(row[c.key]))));
  const ranked = [...section.rows].sort((a, b) => size(b) - size(a)).slice(0, MAX_BARS);
  return {
    title: section.title,
    labels: ranked.map((row) => String(row[labelKey] ?? '')),
    series: columns.map((c) => ({ key: c.key, label: c.label, values: ranked.map((row) => formatCell(row[c.key] ?? 0, c.type) || '0') })),
  };
}

/** Counts of rows per value of [key] (e.g. actions in the audit log). */
function countChart(section: ReportSection | undefined, key: string, label: string): ReportChart | null {
  if (!section || section.rows.length === 0) return null;
  const counts = new Map<string, number>();
  for (const row of section.rows) {
    const value = String(row[key] ?? '');
    counts.set(value, (counts.get(value) ?? 0) + 1);
  }
  const top = [...counts.entries()].sort((a, b) => b[1] - a[1]).slice(0, MAX_BARS);
  return { title: section.title, labels: top.map(([name]) => name), series: [{ key: 'count', label, values: top.map(([, n]) => String(n)) }] };
}

/** The chart of one report, or null when the period has no data to draw. */
export function chartFor(report: string, document: ReportDocument): ReportChart | null {
  const s = document.sections;
  switch (report) {
    case 'financial-summary':
      return sectionChart(s[1], 'month', ['income', 'expense']);
    case 'balance-sheet': {
      const parts = s.filter((section) => section.totals && 'balance' in section.totals);
      if (parts.length === 0) return null;
      return {
        title: document.title,
        labels: parts.map((section) => section.title),
        series: [{ key: 'balance', label: 'Balance', values: parts.map((section) => formatCell(section.totals!.balance ?? 0, 'money') || '0') }],
      };
    }
    case 'trial-balance':
      return sectionChart(s[0], 'name', ['debit', 'credit']);
    case 'farm-performance':
      return sectionChart(s.find((section) => section.columns.some((c) => c.key === 'net')), 'tagNumber', ['income', 'expense']) ?? sectionChart(s[0], 'metric', ['value']);
    case 'animal-growth':
      return sectionChart(s[0], 'tagNumber', ['adg']);
    case 'land':
      return sectionChart(s[0], 'name', ['income', 'expense']);
    case 'audit-log':
      return countChart(s[0], 'action', 'Actions');
    case 'operations':
      return sectionChart(s.find((section) => section.columns.some((c) => c.key === 'actions')), 'user', ['actions']) ?? sectionChart(s[0], 'metric', ['value']);
    default:
      return null;
  }
}

// ---------------------------------------------------------------------------
// Export templates (D078): a saved column choice; empty = every column.
// ---------------------------------------------------------------------------

/** The document with only the chosen columns (sections left with none are dropped). */
export function selectColumns(document: ReportDocument, keys: string[]): ReportDocument {
  if (keys.length === 0) return document;
  const wanted = new Set(keys);
  const sections = document.sections
    .map((section) => {
      const columns = section.columns.filter((c) => wanted.has(c.key));
      const pick = (row: Record<string, Cell>) => Object.fromEntries(columns.map((c) => [c.key, row[c.key] ?? null]));
      return { ...section, columns, rows: section.rows.map(pick), totals: section.totals ? pick(section.totals) : undefined };
    })
    .filter((section) => section.columns.length > 0);
  return { ...document, sections };
}

// ---------------------------------------------------------------------------
// Periods (server-local calendar days, D077 / D078).
// ---------------------------------------------------------------------------

const ymd = (d: Date) => `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
const day = (d: Date, offset = 0) => new Date(d.getFullYear(), d.getMonth(), d.getDate() + offset);

export type ScheduleFrequency = 'DAILY' | 'WEEKLY' | 'MONTHLY';

/** The period a scheduled run covers: yesterday, the last 7 days, or last calendar month. */
export function schedulePeriod(frequency: ScheduleFrequency, runAt: Date): { from: string; to: string } {
  if (frequency === 'DAILY') return { from: ymd(day(runAt, -1)), to: ymd(day(runAt, -1)) };
  if (frequency === 'WEEKLY') return { from: ymd(day(runAt, -7)), to: ymd(day(runAt, -1)) };
  const firstOfThisMonth = new Date(runAt.getFullYear(), runAt.getMonth(), 1);
  return { from: ymd(new Date(runAt.getFullYear(), runAt.getMonth() - 1, 1)), to: ymd(day(firstOfThisMonth, -1)) };
}

/** The next time (server local) after [after] at [timeOfDay] ("HH:mm") on the frequency's day. */
export function nextRunAt(frequency: ScheduleFrequency, timeOfDay: string, after: Date): Date {
  const [hours, minutes] = timeOfDay.split(':').map(Number);
  const at = (d: Date) => new Date(d.getFullYear(), d.getMonth(), d.getDate(), hours, minutes);
  if (frequency === 'MONTHLY') {
    // The 1st of each month, so "last month" is complete.
    let candidate = at(new Date(after.getFullYear(), after.getMonth(), 1));
    if (candidate <= after) candidate = at(new Date(after.getFullYear(), after.getMonth() + 1, 1));
    return candidate;
  }
  if (frequency === 'WEEKLY') {
    // Mondays, so "the last 7 days" is the whole previous week.
    let candidate = at(day(after, (8 - after.getDay()) % 7));
    if (candidate <= after) candidate = at(day(candidate, 7));
    return candidate;
  }
  let candidate = at(after);
  if (candidate <= after) candidate = at(day(after, 1));
  return candidate;
}

export const RANGE_KINDS = ['TODAY', 'LAST_7_DAYS', 'LAST_30_DAYS', 'THIS_MONTH', 'LAST_MONTH', 'THIS_YEAR', 'CUSTOM'] as const;
export type RangeKind = (typeof RANGE_KINDS)[number];

/** A template's date range on [today]: relative ones move with the calendar; CUSTOM keeps its dates. */
export function templateRange(kind: RangeKind, today: Date, custom?: { from?: Date | null; to?: Date | null }): { from: string; to: string } {
  switch (kind) {
    case 'TODAY':
      return { from: ymd(today), to: ymd(today) };
    case 'LAST_7_DAYS':
      return { from: ymd(day(today, -6)), to: ymd(today) };
    case 'LAST_30_DAYS':
      return { from: ymd(day(today, -29)), to: ymd(today) };
    case 'THIS_MONTH':
      return { from: ymd(new Date(today.getFullYear(), today.getMonth(), 1)), to: ymd(today) };
    case 'LAST_MONTH':
      return schedulePeriod('MONTHLY', today);
    case 'THIS_YEAR':
      return { from: ymd(new Date(today.getFullYear(), 0, 1)), to: ymd(today) };
    default:
      return { from: ymd(custom?.from ?? today), to: ymd(custom?.to ?? today) };
  }
}

/** Query parameters of a report for a period (balance sheet: as of its end; trial balance: none). */
export function periodQuery(report: string, period: { from: string; to: string }): Record<string, string> {
  if (report === 'balance-sheet') return { asOf: period.to };
  if (report === 'trial-balance') return {};
  return { from: period.from, to: period.to };
}
