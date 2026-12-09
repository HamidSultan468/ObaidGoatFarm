import { Prisma } from '@prisma/client';
import { describe, expect, it } from 'vitest';
import { graphCheck, overallStatus, repliesCheck, webhookCheck } from './whatsapp.health.js';
import { detectLanguage, parseIntent, periodRange } from './whatsapp.intents.js';
import { formatRupees, WhatsAppQueryService } from './whatsapp.queries.js';
import { reply } from './whatsapp.replies.js';

describe('parseIntent — questions become read-only queries', () => {
  it.each([
    ['goat farm me aj kitna chara istemal hua', 'FEED', 'TODAY'],
    ['aj bank account se kitni transection hui', 'BANK', 'TODAY'],
    ['bank balance kya hai?', 'BALANCE', 'TODAY'],
    ['how much milk this week?', 'MILK', 'WEEK'],
    ['kitni bakriyan hain', 'HERD', 'TODAY'],
    ['is mahine kitna kharcha hua', 'EXPENSE', 'MONTH'],
    ['kal ki aamdani batao', 'INCOME', 'YESTERDAY'],
    ['mere kitne kaam baqi hain', 'TASKS', 'TODAY'],
    ['آج کتنا چارہ لگا؟', 'FEED', 'TODAY'],
    ['آج بینک سے کتنی ٹرانزیکشن ہوئی', 'BANK', 'TODAY'],
  ])('%s → %s / %s', (text, topic, period) => {
    expect(parseIntent(text).intent).toEqual({ type: 'query', topic, period });
  });
});

describe('parseIntent — safety', () => {
  it.each(['G-12 ka record delete karo', 'last entry reverse karo', 'sab data mita do', 'ریکارڈ ڈیلیٹ کریں'])('blocks destructive: %s', (text) => {
    expect(parseIntent(text).intent).toEqual({ type: 'blocked', reason: 'DESTRUCTIVE' });
  });

  it.each(['Ali ko 5000 bhejo', 'transfer 20000 to bank', 'علی کو پیسے بھیجو'])('blocks money transfer: %s', (text) => {
    expect(parseIntent(text).intent).toEqual({ type: 'blocked', reason: 'MONEY_TRANSFER' });
  });

  it('a statement without a question is a record (draft), not a query', () => {
    expect(parseIntent('50 kg chara 3000 me khareeda').intent).toEqual({ type: 'record', text: '50 kg chara 3000 me khareeda' });
    expect(parseIntent('2 bakriyan 90 hazar me bechi').intent.type).toBe('record');
  });

  it('keeps LINK and HELP', () => {
    expect(parseIntent(' link 042137 ').intent).toEqual({ type: 'link', code: '042137' });
    expect(parseIntent('HELP').intent).toEqual({ type: 'help' });
    expect(parseIntent('madad').intent).toEqual({ type: 'help' });
    expect(parseIntent('LINK 12345').intent.type).toBe('record');
  });
});

describe('language detection', () => {
  it('follows the sender', () => {
    expect(detectLanguage('how much feed today?')).toBe('en');
    expect(detectLanguage('aaj kitna chara laga')).toBe('roman');
    expect(detectLanguage('آج کتنا چارہ لگا')).toBe('ur');
    expect(detectLanguage('show me the herd')).toBe('en');
    expect(detectLanguage('G-12 ka record delete karo')).toBe('roman');
  });

  it('fills reply templates in every language', () => {
    expect(reply('en', 'photoSaved', { folder: 'Goat G-12' })).toBe('📁 Photo saved to: Goat G-12');
    expect(reply('roman', 'heard', { text: 'aaj kitna doodh' })).toContain('aaj kitna doodh');
    expect(reply('ur', 'draftCreated', { summary: 'X' })).toContain('X');
  });
});

describe('periodRange (Pakistan, UTC+5)', () => {
  // 2026-12-09 01:00 in Karachi = 2026-12-08 20:00 UTC.
  const now = new Date('2026-12-08T20:00:00Z');

  it('today starts at local midnight', () => {
    const { from, to } = periodRange('TODAY', now);
    expect(from.toISOString()).toBe('2026-12-08T19:00:00.000Z');
    expect(to.toISOString()).toBe('2026-12-09T19:00:00.000Z');
  });

  it('yesterday, last 7 days and this month', () => {
    expect(periodRange('YESTERDAY', now).from.toISOString()).toBe('2026-12-07T19:00:00.000Z');
    expect(periodRange('WEEK', now).from.toISOString()).toBe('2026-12-02T19:00:00.000Z');
    expect(periodRange('MONTH', now).from.toISOString()).toBe('2026-11-30T19:00:00.000Z');
  });
});

describe('formatRupees — exact decimals, no floats', () => {
  it('groups thousands and rounds half up', () => {
    expect(formatRupees(new Prisma.Decimal('1234567.5'))).toBe('Rs 1,234,568');
    expect(formatRupees(new Prisma.Decimal('-90000'))).toBe('-Rs 90,000');
    expect(formatRupees(null)).toBe('Rs 0');
  });
});

describe('who may ask what', () => {
  it('money questions need a finance role', () => {
    expect(WhatsAppQueryService.canAsk('BANK', 'STAFF')).toBe(false);
    expect(WhatsAppQueryService.canAsk('BANK', 'ACCOUNTANT')).toBe(true);
    expect(WhatsAppQueryService.canAsk('BALANCE', 'VIEWER')).toBe(false);
  });

  it('farm questions are open to farm roles', () => {
    expect(WhatsAppQueryService.canAsk('HERD', 'STAFF')).toBe(true);
    expect(WhatsAppQueryService.canAsk('FEED', 'VIEWER')).toBe(true);
    expect(WhatsAppQueryService.canAsk('TASKS', 'VIEWER')).toBe(false);
  });
});

describe('connection health', () => {
  const now = new Date('2026-12-09T00:00:00Z');

  it('worst check decides the status', () => {
    expect(overallStatus([{ key: 'CONFIG', level: 'OK' }, { key: 'VOICE', level: 'INFO' }])).toBe('CONNECTED');
    expect(overallStatus([{ key: 'CONFIG', level: 'OK' }, { key: 'WEBHOOK', level: 'WARN' }])).toBe('DEGRADED');
    expect(overallStatus([{ key: 'CONFIG', level: 'FAIL' }, { key: 'WEBHOOK', level: 'WARN' }])).toBe('DISCONNECTED');
  });

  it('webhook traffic: none or stale is a warning', () => {
    expect(webhookCheck(null, now).level).toBe('WARN');
    expect(webhookCheck(new Date('2026-11-20T00:00:00Z'), now).level).toBe('WARN');
    expect(webhookCheck(new Date('2026-12-08T10:00:00Z'), now).level).toBe('OK');
  });

  it('a rejected token or unreachable Meta is a failure', () => {
    expect(graphCheck({ ok: true, verifiedName: 'Chawli' })).toEqual({ key: 'GRAPH', level: 'OK', detail: 'Chawli' });
    expect(graphCheck({ ok: false, httpStatus: 401, message: 'Invalid OAuth access token' }).detail).toMatch(/Access token rejected/);
    expect(graphCheck({ ok: false, message: 'fetch failed' }).detail).toMatch(/could not be reached/);
  });

  it('a failed last reply degrades the connection', () => {
    expect(repliesCheck({ status: 'FAILED', error: 'Graph API 400' }).level).toBe('WARN');
    expect(repliesCheck({ status: 'SENT', error: null }).level).toBe('OK');
    expect(repliesCheck(null).level).toBe('OK');
  });
});
