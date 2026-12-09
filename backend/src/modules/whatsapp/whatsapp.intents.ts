/**
 * Turns one WhatsApp message (typed text, or the transcript of a voice note)
 * into a structured intent. Deterministic and rule-based on purpose: queries
 * and safety blocks must behave the same way every time and be unit-testable,
 * so only free-form "record this" messages go on to the AI draft pipeline.
 *
 * Understands English, Roman Urdu and Urdu script.
 */

export type ReplyLanguage = 'en' | 'roman' | 'ur';

export type QueryTopic = 'FEED' | 'BANK' | 'BALANCE' | 'HERD' | 'MILK' | 'EXPENSE' | 'INCOME' | 'TASKS';

export type QueryPeriod = 'TODAY' | 'YESTERDAY' | 'WEEK' | 'MONTH';

/** Why a message was refused instead of acted on. */
export type BlockReason = 'DESTRUCTIVE' | 'MONEY_TRANSFER';

export type WhatsAppIntent =
  | { type: 'link'; code: string }
  | { type: 'help' }
  | { type: 'query'; topic: QueryTopic; period: QueryPeriod }
  | { type: 'blocked'; reason: BlockReason }
  | { type: 'record'; text: string };

export interface ParsedMessage {
  intent: WhatsAppIntent;
  language: ReplyLanguage;
}

const URDU_SCRIPT = /[؀-ۿ]/;

/** Roman Urdu marker words: if any appear, reply in Roman Urdu rather than English. */
const ROMAN_MARKERS =
  /\b(aaj|aj|kal|kitna|kitni|kitne|kya|kia|batao|bataen|bataein|hai|hain|hua|hui|huay|hue|mein|ka|ko|karo|karain|karen|kar do|chara|bakri|bakriyan|doodh|dudh|kharcha|kharch|aamdani|amdani|hafte|hafta|mahine|mahina|madad|janwar|jaanwar|baqaya|paise|paisay|raqam|hatao|mitao)\b/;

/** A query must ask something; "50 kg chara 3000 me khareeda" is a record, not a question. */
const QUESTION =
  /(\?|\b(how much|how many|what|show|tell|report|status|summary|total|kitna|kitni|kitne|kya|kia|batao|bataen|bataein|dikhao|hisab|hisaab)\b|کتنا|کتنی|کتنے|کیا|بتاؤ|بتائیں|دکھاؤ|حساب|؟)/;

const TOPICS: Array<{ topic: QueryTopic; pattern: RegExp }> = [
  // BALANCE before BANK: "bank balance" is a balance question.
  { topic: 'BALANCE', pattern: /\b(balance|baqaya|baqaaya|bachat)\b|بیلنس|بقایا/ },
  { topic: 'BANK', pattern: /\b(bank|transactions?|transections?|trasactions?|len ?den)\b|بینک|ٹرانزیکشن|لین دین/ },
  { topic: 'FEED', pattern: /\b(chara|charah|chaara|feed|fodder|wanda|vanda|khal|bhoosa|silage)\b|چارہ|چارا|ونڈا|کھل|بھوسہ/ },
  { topic: 'MILK', pattern: /\b(doodh|dudh|milk)\b|دودھ/ },
  { topic: 'HERD', pattern: /\b(bakri|bakriyan|bakriyon|bakray|goats?|herd|janwar|jaanwar|animals?|rewar)\b|بکری|بکریاں|بکریوں|جانور|ریوڑ/ },
  { topic: 'EXPENSE', pattern: /\b(kharcha|kharch|kharche|expenses?|spent|spending)\b|خرچ|خرچہ|اخراجات/ },
  { topic: 'INCOME', pattern: /\b(aamdani|amdani|income|kamai|earning|earnings|sales)\b|آمدنی|کمائی/ },
  { topic: 'TASKS', pattern: /\b(tasks?|kaam|duty)\b|کام|ٹاسک/ },
];

/** Deleting / reversing / wiping data is never done from a chat message. */
const DESTRUCTIVE =
  /\b(delete|remove|erase|wipe|destroy|reverse|undo|cancel|hatao|hata do|hata den|mitao|mita do|mita den|khatam karo|khatam kar do|saaf karo)\b|ڈیلیٹ|مٹا|ہٹا|ختم کر|صاف کر/;

/** Moving money or paying someone is never done from a chat message. */
const MONEY_TRANSFER =
  /\b(transfer|send money|send payment|bhejo|bhej do|bhej den|payment karo|paise bhejo|paisay bhejo|raqam bhejo)\b|بھیج|ٹرانسفر|ادائیگی کر/;

function periodOf(text: string): QueryPeriod {
  if (/\b(yesterday|kal)\b|کل/.test(text)) return 'YESTERDAY';
  if (/\b(week|hafte|hafta|haftay)\b|ہفتے|ہفتہ/.test(text)) return 'WEEK';
  if (/\b(month|mahine|mahina|mahinay)\b|مہینے|مہینہ/.test(text)) return 'MONTH';
  return 'TODAY';
}

export function detectLanguage(text: string): ReplyLanguage {
  if (URDU_SCRIPT.test(text)) return 'ur';
  if (ROMAN_MARKERS.test(text.toLowerCase())) return 'roman';
  return 'en';
}

export function parseIntent(body: string): ParsedMessage {
  const raw = body.trim();
  const text = raw.toLowerCase().replace(/\s+/g, ' ');
  const language = detectLanguage(raw);

  const link = /^link\s+(\d{6})$/i.exec(raw);
  if (link) return { intent: { type: 'link', code: link[1] }, language };
  if (/^(help|madad|menu|\?|مدد)$/i.test(text)) return { intent: { type: 'help' }, language };

  if (DESTRUCTIVE.test(text)) return { intent: { type: 'blocked', reason: 'DESTRUCTIVE' }, language };
  if (MONEY_TRANSFER.test(text)) return { intent: { type: 'blocked', reason: 'MONEY_TRANSFER' }, language };

  if (QUESTION.test(text)) {
    const match = TOPICS.find((t) => t.pattern.test(text));
    if (match) return { intent: { type: 'query', topic: match.topic, period: periodOf(text) }, language };
  }

  return { intent: { type: 'record', text: raw }, language };
}

/** Start (inclusive) and end (exclusive) of a period in the workspace's time zone (Pakistan: fixed UTC+5, no DST). */
export function periodRange(period: QueryPeriod, now = new Date(), utcOffsetMinutes = 300): { from: Date; to: Date } {
  const offsetMs = utcOffsetMinutes * 60_000;
  const local = new Date(now.getTime() + offsetMs);
  const startOfToday = Date.UTC(local.getUTCFullYear(), local.getUTCMonth(), local.getUTCDate()) - offsetMs;
  const day = 86_400_000;
  switch (period) {
    case 'TODAY':
      return { from: new Date(startOfToday), to: new Date(startOfToday + day) };
    case 'YESTERDAY':
      return { from: new Date(startOfToday - day), to: new Date(startOfToday) };
    case 'WEEK':
      return { from: new Date(startOfToday - 6 * day), to: new Date(startOfToday + day) };
    case 'MONTH': {
      const startOfMonth = Date.UTC(local.getUTCFullYear(), local.getUTCMonth(), 1) - offsetMs;
      return { from: new Date(startOfMonth), to: new Date(startOfToday + day) };
    }
  }
}
