import { URDU_ACCOUNTS, URDU_ENUMS, URDU_PHRASES } from './export-urdu.generated.js';

/** Languages exported files can be written in (the app's two languages). */
export type ExportLang = 'en' | 'ur';

export const parseLang = (value: unknown): ExportLang => (value === 'ur' ? 'ur' : 'en');

const URDU_MONTHS = ['جنوری', 'فروری', 'مارچ', 'اپریل', 'مئی', 'جون', 'جولائی', 'اگست', 'ستمبر', 'اکتوبر', 'نومبر', 'دسمبر'];
const EN_MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/** `03 Dec 2026` / `03 دسمبر 2026` — English digits in both languages. */
export function formatDay(date: Date, lang: ExportLang): string {
  const d = String(date.getUTCDate()).padStart(2, '0');
  const months = lang === 'ur' ? URDU_MONTHS : EN_MONTHS;
  return `${d} ${months[date.getUTCMonth()]} ${date.getUTCFullYear()}`;
}

/** Translates a known English phrase; anything else (user data) is returned as it came. */
export function tr(lang: ExportLang, english: string): string {
  return lang === 'ur' ? (URDU_PHRASES[english] ?? english) : english;
}

/** "Leased in" / "LEASED_IN" -> the Urdu word; unknown values stay as they are. */
export function trEnum(lang: ExportLang, value: string): string {
  if (lang !== 'ur') return value;
  const key = value.trim().toUpperCase().replace(/\s+/g, '_');
  return URDU_ENUMS[key] ?? value;
}

/** The default accounts have Urdu names; accounts the user made keep their own name. */
export function trAccount(lang: ExportLang, name: string): string {
  return lang === 'ur' ? (URDU_ACCOUNTS[name] ?? name) : name;
}

/** "01 Oct 2026 – 31 Oct 2026" / "As of 01 Oct 2026" written in English by the report builder, re-written in [lang]. */
export function translatePeriod(lang: ExportLang, period: string): string {
  if (lang !== 'ur') return period;
  const swap = (text: string) =>
    text.replace(/\b(\d{2}) ([A-Z][a-z]{2}) (\d{4})\b/g, (match, d: string, mon: string, y: string) => {
      const i = EN_MONTHS.indexOf(mon);
      return i < 0 ? match : `${d} ${URDU_MONTHS[i]} ${y}`;
    });
  const asOf = /^As of (.+)$/.exec(period);
  return asOf ? `بتاریخ ${swap(asOf[1])}` : swap(period);
}
