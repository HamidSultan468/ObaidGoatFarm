import { trAccount, trEnum, translatePeriod, tr, type ExportLang } from '../../common/i18n/export-i18n.js';
import { formatCell, type Cell, type ReportColumn, type ReportDocument, type ReportSection } from './report-table.js';

const ENUM_COLUMNS = new Set(['type', 'status', 'tenure', 'sex']);

function cell(lang: ExportLang, column: ReportColumn, value: Cell | undefined): Cell {
  if (value === null || value === undefined || value === '' || typeof value !== 'string' || column.type !== 'text') return value ?? null;
  if (column.key === 'metric' || column.key === 'area') return tr(lang, value);
  if (column.key === 'name') return tr(lang, trAccount(lang, value));
  if (ENUM_COLUMNS.has(column.key)) {
    const word = trEnum(lang, value);
    return word !== value ? word : tr(lang, value);
  }
  if (column.key === 'code' || column.key === 'tagNumber') return value;
  return tr(lang, value);
}

function section(lang: ExportLang, s: ReportSection): ReportSection {
  const titleMatch = /^Actions matching "(.*)"( \(latest 2000\))?$/.exec(s.title);
  const title = titleMatch
    ? lang === 'ur'
      ? `"${titleMatch[1]}" سے ملتی کارروائیاں${titleMatch[2] ? ' (تازہ ترین 2000)' : ''}`
      : s.title
    : tr(lang, s.title);
  const columns = s.columns.map((c) => ({ ...c, label: tr(lang, c.label) }));
  const row = (r: Record<string, Cell>) => Object.fromEntries(s.columns.map((c) => [c.key, cell(lang, c, r[c.key])]));
  return { title, columns, rows: s.rows.map(row), totals: s.totals ? row(s.totals) : undefined };
}

/**
 * The report builder writes English; this returns the same document with every
 * fixed phrase (titles, headings, metric names, default account names, enum
 * words, the period) in [lang]. User data — names, memos — is left untouched.
 */
export function localizeDocument(doc: ReportDocument, lang: ExportLang): ReportDocument {
  if (lang === 'en') return { ...doc, lang };
  return {
    ...doc,
    lang,
    title: tr(lang, doc.title),
    period: translatePeriod(lang, doc.period),
    sections: doc.sections.map((s) => section(lang, s)),
  };
}

export { formatCell };
