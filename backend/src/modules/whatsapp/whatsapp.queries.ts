import { Injectable } from '@nestjs/common';
import { Prisma, type WorkspaceRole } from '@prisma/client';
import { FARM_REPORT_VIEWERS, FINANCE_VIEWERS, TASK_VIEWERS } from '../../common/roles/record-roles.js';
import { PrismaService } from '../../prisma/prisma.service.js';
import { periodRange, type QueryPeriod, type QueryTopic, type ReplyLanguage } from './whatsapp.intents.js';
import { reply } from './whatsapp.replies.js';

/** Words that mark an expense account, memo or stock item as animal feed. */
const FEED_WORDS = ['feed', 'fodder', 'chara', 'chaara', 'wanda', 'vanda', 'khal', 'bhoosa', 'silage', 'چارہ', 'ونڈا', 'کھل', 'بھوسہ'];

const PERIOD_LABEL: Record<QueryPeriod, Record<ReplyLanguage, string>> = {
  TODAY: { en: 'Today', roman: 'Aaj', ur: 'آج' },
  YESTERDAY: { en: 'Yesterday', roman: 'Kal', ur: 'کل' },
  WEEK: { en: 'Last 7 days', roman: 'Pichle 7 din', ur: 'پچھلے 7 دن' },
  MONTH: { en: 'This month', roman: 'Is mahine', ur: 'اس مہینے' },
};

/** Exact decimal → "Rs 12,500" (rounded to whole rupees for a chat reply; no float ever touches the value). */
export function formatRupees(value: Prisma.Decimal | null | undefined): string {
  const decimal = value ?? new Prisma.Decimal(0);
  const negative = decimal.isNegative();
  const whole = decimal.abs().toDecimalPlaces(0, Prisma.Decimal.ROUND_HALF_UP).toFixed(0);
  return `${negative ? '-' : ''}Rs ${whole.replace(/\B(?=(\d{3})+(?!\d))/g, ',')}`;
}

function formatQuantity(value: Prisma.Decimal | null | undefined): string {
  return (value ?? new Prisma.Decimal(0)).toDecimalPlaces(2).toString();
}

/** Read-only answers to WhatsApp questions. Never writes anything. */
@Injectable()
export class WhatsAppQueryService {
  constructor(private readonly prisma: PrismaService) {}

  /** Who may ask what — the same role groups the app's own report screens use. */
  static canAsk(topic: QueryTopic, role: WorkspaceRole): boolean {
    switch (topic) {
      case 'BANK':
      case 'BALANCE':
      case 'EXPENSE':
      case 'INCOME':
        return FINANCE_VIEWERS.includes(role);
      case 'HERD':
      case 'MILK':
        return FARM_REPORT_VIEWERS.includes(role) || role === 'ACCOUNTANT';
      case 'FEED':
        // Stock is visible to every member; the money part is added only for finance viewers.
        return true;
      case 'TASKS':
        return role !== 'VIEWER';
    }
  }

  async answer(workspaceId: string, userId: string, role: WorkspaceRole, topic: QueryTopic, period: QueryPeriod, lang: ReplyLanguage, now = new Date()): Promise<string> {
    if (!WhatsAppQueryService.canAsk(topic, role)) return reply(lang, 'noPermission');
    const range = periodRange(period, now);
    const label = PERIOD_LABEL[period][lang];
    switch (topic) {
      case 'FEED':
        return this.feed(workspaceId, range, label, lang, FINANCE_VIEWERS.includes(role));
      case 'BANK':
        return this.bank(workspaceId, range, label, lang);
      case 'BALANCE':
        return this.balance(workspaceId, lang);
      case 'HERD':
        return this.herd(workspaceId, lang);
      case 'MILK':
        return this.milk(workspaceId, range, label, lang);
      case 'EXPENSE':
      case 'INCOME':
        return this.profitLine(workspaceId, range, label, lang, topic);
      case 'TASKS':
        return this.tasks(workspaceId, userId, role, lang, now);
    }
  }

  private postedIn(workspaceId: string, range: { from: Date; to: Date }): Prisma.JournalEntryWhereInput {
    return { workspaceId, status: 'POSTED', isHousehold: false, postedAt: { gte: range.from, lt: range.to } };
  }

  /**
   * Feed: there is no separate daily feed-use log in the system, so the
   * honest answer is money spent on feed (expense lines whose account or memo
   * names feed) plus the feed stock left in Inventory.
   */
  private async feed(workspaceId: string, range: { from: Date; to: Date }, label: string, lang: ReplyLanguage, canSeeMoney: boolean) {
    const nameMatches = FEED_WORDS.map((w) => ({ name: { contains: w, mode: 'insensitive' as const } }));
    const stock = await this.prisma.inventoryItem.findMany({
      where: { workspaceId, OR: [...nameMatches, ...FEED_WORDS.map((w) => ({ category: { contains: w, mode: 'insensitive' as const } }))] },
      orderBy: { name: 'asc' },
      take: 8,
    });
    const stockText = stock.length ? stock.map((i) => `${i.name} ${formatQuantity(i.quantity)} ${i.unit}`).join(', ') : null;

    let spentText: string | null = null;
    if (canSeeMoney) {
      const lines = await this.prisma.journalLine.aggregate({
        _sum: { amount: true },
        _count: { _all: true },
        where: {
          amount: { gt: 0 },
          account: { type: 'EXPENSE' },
          journalEntry: this.postedIn(workspaceId, range),
          OR: [{ account: { OR: nameMatches } }, { journalEntry: { OR: FEED_WORDS.map((w) => ({ memo: { contains: w, mode: 'insensitive' as const } })) } }],
        },
      });
      spentText = `${formatRupees(lines._sum.amount)} (${lines._count._all})`;
    }

    const t = {
      en: [`🌾 ${label} — feed`, spentText && `Spent on feed: ${spentText}`, `Feed stock: ${stockText ?? 'no feed items in Inventory'}`, 'Note: daily feed use is not logged separately; update stock in Inventory after feeding.'],
      roman: [`🌾 ${label} — chara`, spentText && `Chare par kharcha: ${spentText}`, `Chare ka stock: ${stockText ?? 'Inventory mein chara darj nahi'}`, 'Note: roz ka chara alag darj nahi hota; khilane ke baad Inventory mein stock update karain.'],
      ur: [`🌾 ${label} — چارہ`, spentText && `چارے پر خرچ: ${spentText}`, `چارے کا اسٹاک: ${stockText ?? 'انوینٹری میں چارہ درج نہیں'}`, 'نوٹ: روزانہ کا چارہ الگ درج نہیں ہوتا؛ کھلانے کے بعد انوینٹری میں اسٹاک اپڈیٹ کریں۔'],
    }[lang];
    return t.filter(Boolean).join('\n');
  }

  private async bank(workspaceId: string, range: { from: Date; to: Date }, label: string, lang: ReplyLanguage) {
    const bankLine: Prisma.JournalLineWhereInput = { account: { kind: 'BANK', isHousehold: false }, journalEntry: this.postedIn(workspaceId, range) };
    const [moneyIn, moneyOut, entries] = await Promise.all([
      this.prisma.journalLine.aggregate({ _sum: { amount: true }, where: { ...bankLine, amount: { gt: 0 } } }),
      this.prisma.journalLine.aggregate({ _sum: { amount: true }, where: { ...bankLine, amount: { lt: 0 } } }),
      this.prisma.journalEntry.findMany({
        where: { ...this.postedIn(workspaceId, range), lines: { some: { account: { kind: 'BANK', isHousehold: false } } } },
        include: { lines: { where: { account: { kind: 'BANK' } }, select: { amount: true } } },
        orderBy: { postedAt: 'desc' },
      }),
    ]);
    const list = entries.slice(0, 5).map((e) => {
      const amount = e.lines.reduce((sum, l) => sum.plus(l.amount), new Prisma.Decimal(0));
      return `• ${amount.isNegative() ? '↑' : '↓'} ${formatRupees(amount.abs())} — ${e.memo ?? e.documentNumber ?? e.entryType}`;
    });
    const head = {
      en: [`🏦 ${label} — bank transactions: ${entries.length}`, `Money in: ${formatRupees(moneyIn._sum.amount)}`, `Money out: ${formatRupees(moneyOut._sum.amount?.abs())}`],
      roman: [`🏦 ${label} — bank transactions: ${entries.length}`, `Aaye: ${formatRupees(moneyIn._sum.amount)}`, `Gaye: ${formatRupees(moneyOut._sum.amount?.abs())}`],
      ur: [`🏦 ${label} — بینک ٹرانزیکشن: ${entries.length}`, `آئے: ${formatRupees(moneyIn._sum.amount)}`, `گئے: ${formatRupees(moneyOut._sum.amount?.abs())}`],
    }[lang];
    return [...head, ...list].join('\n');
  }

  private async balance(workspaceId: string, lang: ReplyLanguage) {
    const accounts = await this.prisma.account.findMany({ where: { workspaceId, isActive: true, isHousehold: false, kind: { in: ['CASH', 'BANK'] } }, orderBy: { code: 'asc' } });
    const sums = await this.prisma.journalLine.groupBy({
      by: ['accountId'],
      _sum: { amount: true },
      where: { accountId: { in: accounts.map((a) => a.id) }, journalEntry: { workspaceId, status: 'POSTED' } },
    });
    const byId = new Map(sums.map((s) => [s.accountId, s._sum.amount]));
    const title = { en: '💰 Cash & bank balance', roman: '💰 Cash aur bank balance', ur: '💰 کیش اور بینک بیلنس' }[lang];
    return [title, ...accounts.map((a) => `• ${a.name}: ${formatRupees(byId.get(a.id))}`)].join('\n');
  }

  private async herd(workspaceId: string, lang: ReplyLanguage) {
    const [bySex, sick] = await Promise.all([
      this.prisma.animal.groupBy({ by: ['sex'], _count: { _all: true }, where: { workspaceId, status: 'ACTIVE' } }),
      this.prisma.animal.count({ where: { workspaceId, status: 'ACTIVE', healthStatus: { not: 'HEALTHY' } } }),
    ]);
    const count = (sex: string) => bySex.find((g) => g.sex === sex)?._count._all ?? 0;
    const total = bySex.reduce((n, g) => n + g._count._all, 0);
    return {
      en: `🐐 Active animals: ${total} (female ${count('FEMALE')}, male ${count('MALE')})\nNeed attention: ${sick}`,
      roman: `🐐 Maujooda janwar: ${total} (mada ${count('FEMALE')}, nar ${count('MALE')})\nTawajjo chahiye: ${sick}`,
      ur: `🐐 موجودہ جانور: ${total} (مادہ ${count('FEMALE')}، نر ${count('MALE')})\nتوجہ چاہیے: ${sick}`,
    }[lang];
  }

  private async milk(workspaceId: string, range: { from: Date; to: Date }, label: string, lang: ReplyLanguage) {
    const result = await this.prisma.milkRecord.aggregate({ _sum: { quantityL: true }, _count: { _all: true }, where: { workspaceId, recordDate: { gte: range.from, lt: range.to } } });
    const litres = formatQuantity(result._sum.quantityL);
    return {
      en: `🥛 ${label} — milk: ${litres} L (${result._count._all} records)`,
      roman: `🥛 ${label} — doodh: ${litres} litre (${result._count._all} records)`,
      ur: `🥛 ${label} — دودھ: ${litres} لیٹر (${result._count._all} ریکارڈ)`,
    }[lang];
  }

  private async profitLine(workspaceId: string, range: { from: Date; to: Date }, label: string, lang: ReplyLanguage, topic: 'EXPENSE' | 'INCOME') {
    const type = topic === 'EXPENSE' ? 'EXPENSE' : 'INCOME';
    const result = await this.prisma.journalLine.aggregate({ _sum: { amount: true }, where: { account: { type }, journalEntry: this.postedIn(workspaceId, range) } });
    // Expense accounts carry debits (positive); income accounts carry credits (negative).
    const total = (result._sum.amount ?? new Prisma.Decimal(0)).times(topic === 'EXPENSE' ? 1 : -1);
    const word = topic === 'EXPENSE' ? { en: 'expenses', roman: 'kharcha', ur: 'خرچ' } : { en: 'income', roman: 'aamdani', ur: 'آمدنی' };
    return `${topic === 'EXPENSE' ? '📉' : '📈'} ${label} — ${word[lang]}: ${formatRupees(total)}`;
  }

  private async tasks(workspaceId: string, userId: string, role: WorkspaceRole, lang: ReplyLanguage, now: Date) {
    const mine = !TASK_VIEWERS.includes(role);
    const where: Prisma.StaffTaskWhereInput = { workspaceId, status: { in: ['PENDING', 'IN_PROGRESS'] }, ...(mine ? { assignedToUserId: userId } : {}) };
    const [open, overdue] = await Promise.all([this.prisma.staffTask.count({ where }), this.prisma.staffTask.count({ where: { ...where, dueAt: { lt: now } } })]);
    return {
      en: `📋 Open tasks${mine ? ' (yours)' : ''}: ${open}\nOverdue: ${overdue}`,
      roman: `📋 Baqi kaam${mine ? ' (aap ke)' : ''}: ${open}\nDer ho chuki: ${overdue}`,
      ur: `📋 باقی کام${mine ? ' (آپ کے)' : ''}: ${open}\nتاخیر والے: ${overdue}`,
    }[lang];
  }
}
