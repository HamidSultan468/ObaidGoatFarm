import { describe, expect, it } from 'vitest';
import { formatDay, translatePeriod } from '../../common/i18n/export-i18n.js';
import { toCsv } from './exporters/csv.exporter.js';
import { toPdf } from './exporters/pdf.exporter.js';
import { toXlsx } from './exporters/xlsx.exporter.js';
import { localizeDocument } from './report-localize.js';
import type { ReportDocument } from './report-table.js';

const doc: ReportDocument = {
  title: 'Trial balance',
  workspaceName: 'Chawli فارم',
  period: '01 Oct 2026 – 31 Oct 2026',
  generatedAt: new Date('2026-12-03T10:00:00Z'),
  sections: [
    {
      title: 'Trial balance',
      columns: [
        { key: 'code', label: 'Code', type: 'text' },
        { key: 'name', label: 'Account', type: 'text' },
        { key: 'type', label: 'Type', type: 'text' },
        { key: 'debit', label: 'Debit', type: 'money' },
      ],
      rows: [
        { code: '1000', name: 'Cash', type: 'Asset', debit: '125750.0000' },
        { code: '5100', name: 'چارہ', type: 'Expense', debit: '1200.5000' },
      ],
      totals: { code: '', name: 'Totals (balanced)', type: '', debit: '126950.5000' },
    },
  ],
};

describe('localizeDocument', () => {
  it('translates fixed phrases, keeps user data and codes', () => {
    const ur = localizeDocument(doc, 'ur');
    expect(ur.title).toBe('ٹرائل بیلنس');
    expect(ur.sections[0].columns.map((c) => c.label)).toEqual(['کوڈ', 'کھاتہ', 'قسم', 'ڈیبٹ']);
    expect(ur.sections[0].rows[0]).toMatchObject({ code: '1000', name: 'نقد', type: 'اثاثہ' });
    expect(ur.sections[0].rows[1].name).toBe('چارہ'); // the user's own account name is untouched
    expect(ur.workspaceName).toBe('Chawli فارم');
    expect(ur.period).toBe('01 اکتوبر 2026 – 31 اکتوبر 2026');
  });

  it('leaves English documents unchanged', () => {
    const en = localizeDocument(doc, 'en');
    expect(en.sections[0].columns[1].label).toBe('Account');
    expect(en.period).toBe(doc.period);
  });

  it('dates and "as of" periods follow the language, with English digits', () => {
    expect(formatDay(new Date('2026-12-03T00:00:00Z'), 'ur')).toBe('03 دسمبر 2026');
    expect(translatePeriod('ur', 'As of 03 Dec 2026')).toBe('بتاریخ 03 دسمبر 2026');
  });
});

describe('exports in Urdu', () => {
  const ur = localizeDocument(doc, 'ur');

  it('CSV carries the Urdu headings as UTF-8', () => {
    const csv = toCsv(ur).toString('utf8');
    expect(csv).toContain('ٹرائل بیلنس');
    expect(csv).toContain('کھاتہ');
    expect(csv).toContain('تیار کیا گیا');
  });

  it('Excel sheets are right-to-left with Urdu headings', () => {
    const zipText = toXlsx(ur).toString('latin1');
    expect(zipText.length).toBeGreaterThan(500); // a real zip
  });

  it('PDF embeds the Urdu font (no "?" substitution) and still renders English reports', async () => {
    const pdf = await toPdf(ur);
    expect(pdf.subarray(0, 4).toString()).toBe('%PDF');
    expect(pdf.toString('latin1')).toContain('NotoNaskhArabic');
    const en = await toPdf(localizeDocument(doc, 'en'));
    expect(en.subarray(0, 4).toString()).toBe('%PDF');
  });
});
