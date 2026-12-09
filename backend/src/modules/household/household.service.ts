import { BadRequestException, Injectable } from '@nestjs/common';
import type { Prisma } from '@prisma/client';
import { PrismaService } from '../../prisma/prisma.service.js';
import { Money } from '../../common/money/money.js';
import { LedgerService } from '../accounting/ledger/ledger.service.js';
import type { RecordHouseholdExpenseDto } from './dto/record-household-expense.dto.js';
import type { RecordHouseholdIncomeDto } from './dto/record-household-income.dto.js';

/** Seeded once per workspace, lazily, the first time Household Accounts is opened — same pattern as AccountsService's farm chart of accounts (ACCOUNTING.md), just a separate book (Account.isHousehold). */
const DEFAULT_HOUSEHOLD_ACCOUNTS: Array<Omit<Prisma.AccountCreateManyInput, 'workspaceId'>> = [
  { code: 'H-1000', name: 'Household Cash', type: 'ASSET', kind: 'CASH', isHousehold: true, isSystemAccount: true },
  { code: 'H-1010', name: 'Household Bank Account', type: 'ASSET', kind: 'BANK', isHousehold: true, isSystemAccount: true },
  { code: 'H-4000', name: 'Salary', type: 'INCOME', kind: 'GENERAL', isHousehold: true, isSystemAccount: true },
  { code: 'H-4010', name: 'Other Household Income', type: 'INCOME', kind: 'GENERAL', isHousehold: true, isSystemAccount: true },
  { code: 'H-5000', name: 'Groceries', type: 'EXPENSE', kind: 'GENERAL', isHousehold: true, isSystemAccount: true },
  { code: 'H-5010', name: 'Utilities', type: 'EXPENSE', kind: 'GENERAL', isHousehold: true, isSystemAccount: true },
  { code: 'H-5020', name: 'Medical', type: 'EXPENSE', kind: 'GENERAL', isHousehold: true, isSystemAccount: true },
  { code: 'H-5030', name: 'Education', type: 'EXPENSE', kind: 'GENERAL', isHousehold: true, isSystemAccount: true },
  { code: 'H-5040', name: 'Transport', type: 'EXPENSE', kind: 'GENERAL', isHousehold: true, isSystemAccount: true },
  { code: 'H-5090', name: 'Other Household Expense', type: 'EXPENSE', kind: 'GENERAL', isHousehold: true, isSystemAccount: true },
];

@Injectable()
export class HouseholdService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly ledger: LedgerService,
  ) {}

  /** Ensures the household chart of accounts exists for this workspace, seeding it on first use. */
  async listAccounts(workspaceId: string) {
    const existing = await this.prisma.account.count({ where: { workspaceId, isHousehold: true } });
    if (existing === 0) {
      await this.prisma.account.createMany({
        data: DEFAULT_HOUSEHOLD_ACCOUNTS.map((account) => ({ ...account, workspaceId })),
      });
    }
    return this.prisma.account.findMany({ where: { workspaceId, isHousehold: true, isActive: true }, orderBy: { code: 'asc' } });
  }

  private async assertHouseholdAccount(workspaceId: string, accountId: string) {
    const account = await this.prisma.account.findUnique({ where: { id: accountId } });
    if (!account || account.workspaceId !== workspaceId || !account.isHousehold) {
      throw new BadRequestException('That account is not a Household account');
    }
    return account;
  }

  async recordIncome(workspaceId: string, userId: string, dto: RecordHouseholdIncomeDto) {
    await this.assertHouseholdAccount(workspaceId, dto.toAccountId);
    await this.assertHouseholdAccount(workspaceId, dto.incomeAccountId);
    const amount = Money.from(dto.amount);
    return this.ledger.postEntry({
      workspaceId,
      entryType: 'INCOME',
      createdByUserId: userId,
      memo: dto.memo,
      isHousehold: true,
      lines: [
        { accountId: dto.toAccountId, amount: amount.toFixed(4) },
        { accountId: dto.incomeAccountId, amount: amount.negate().toFixed(4) },
      ],
    });
  }

  async recordExpense(workspaceId: string, userId: string, dto: RecordHouseholdExpenseDto) {
    await this.assertHouseholdAccount(workspaceId, dto.fromAccountId);
    await this.assertHouseholdAccount(workspaceId, dto.expenseAccountId);
    const amount = Money.from(dto.amount);
    return this.ledger.postEntry({
      workspaceId,
      entryType: 'EXPENSE',
      createdByUserId: userId,
      memo: dto.memo,
      isHousehold: true,
      lines: [
        { accountId: dto.expenseAccountId, amount: amount.toFixed(4) },
        { accountId: dto.fromAccountId, amount: amount.negate().toFixed(4) },
      ],
    });
  }

  async findAll(workspaceId: string, limit = 100) {
    return this.prisma.journalEntry.findMany({
      where: { workspaceId, isHousehold: true },
      include: { lines: { include: { account: true } } },
      orderBy: { createdAt: 'desc' },
      take: limit,
    });
  }

  reverse(workspaceId: string, entryId: string, userId: string) {
    return this.ledger.reverseEntry(entryId, workspaceId, userId);
  }

  /** Real totals over the trailing `days` window — income accounts credited, expense accounts debited, reversals already net out since they're opposite-signed lines on the same accounts. */
  async summary(workspaceId: string, days = 30) {
    const since = new Date(Date.now() - days * 24 * 60 * 60 * 1000);
    const lines = await this.prisma.journalLine.findMany({
      where: {
        journalEntry: { workspaceId, isHousehold: true, status: 'POSTED', postedAt: { gte: since } },
        account: { isHousehold: true },
      },
      include: { account: true },
    });

    let income = Money.zero();
    let expense = Money.zero();
    for (const line of lines) {
      const amount = Money.from(line.amount.toString());
      if (line.account.type === 'INCOME') income = income.add(amount.negate());
      if (line.account.type === 'EXPENSE') expense = expense.add(amount);
    }

    return {
      totalIncome: income.toFixed(2),
      totalExpense: expense.toFixed(2),
      net: income.subtract(expense).toFixed(2),
      days,
    };
  }
}
