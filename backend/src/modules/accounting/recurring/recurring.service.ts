import { BadRequestException, Injectable, Logger, NotFoundException } from '@nestjs/common';
import { Prisma, type RecurrenceFrequency, type RecurringRunMode, type RecurringTemplate } from '@prisma/client';
import { Money } from '../../../common/money/money.js';
import { PrismaService } from '../../../prisma/prisma.service.js';
import { LedgerService } from '../ledger/ledger.service.js';
import type { CreateRecurringTemplateDto } from './dto/create-recurring-template.dto.js';

/** At most this many missed periods are caught up per template in one pass. */
export const MAX_CATCH_UP = 24;

const isUniqueViolation = (error: unknown) => error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2002';

/**
 * Recurring income/expense (D076): posted automatically on the due date by a
 * daily worker and by a check when the app opens, or by hand with Run now.
 * Every posting is recorded as a run (AUTO or MANUAL) whose unique
 * (template, due date) key makes sure a due date is never posted twice.
 */
@Injectable()
export class RecurringService {
  private readonly logger = new Logger(RecurringService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly ledger: LedgerService,
  ) {}

  /** Every money value in this API is an exact, consistently-formatted decimal string (DECISIONS.md D004) — never a raw Prisma Decimal, whose JSON form can drop trailing zeros. */
  private withExactAmount<T extends { amount: { toString(): string } }>(template: T) {
    return { ...template, amount: Money.from(template.amount.toString()).toFixed(4) };
  }

  async create(workspaceId: string, dto: CreateRecurringTemplateDto, userId?: string) {
    const template = await this.prisma.recurringTemplate.create({
      data: {
        workspaceId,
        createdByUserId: userId,
        name: dto.name,
        entryType: dto.entryType,
        fromAccountId: dto.fromAccountId,
        toAccountId: dto.toAccountId,
        contactId: dto.contactId,
        amount: dto.amount,
        memo: dto.memo,
        frequency: dto.frequency,
        nextRunDate: new Date(dto.nextRunDate),
      },
    });
    return this.withExactAmount(template);
  }

  async findAll(workspaceId: string) {
    const templates = await this.prisma.recurringTemplate.findMany({ where: { workspaceId }, orderBy: { nextRunDate: 'asc' } });
    return templates.map((t) => this.withExactAmount(t));
  }

  async setActive(workspaceId: string, templateId: string, isActive: boolean) {
    const template = await this.require(workspaceId, templateId);
    const updated = await this.prisma.recurringTemplate.update({ where: { id: template.id }, data: { isActive } });
    return this.withExactAmount(updated);
  }

  /** Run now: posts the next due date at once (recorded as a MANUAL run). */
  async runNow(workspaceId: string, templateId: string, userId: string) {
    const template = await this.require(workspaceId, templateId);
    if (!template.isActive) {
      throw new BadRequestException('This recurring template is inactive');
    }
    const result = await this.postRun(template, 'MANUAL', userId);
    if (!result) throw new BadRequestException('This due date was just posted; try again');
    return result.entry;
  }

  /**
   * Posts every active template whose due date has come (catching up missed
   * periods), for one workspace (app-start check) or all (daily worker).
   * Returns how many entries were posted. One template failing never stops the others.
   */
  async runDue(workspaceId?: string, now = new Date()): Promise<number> {
    const templates = await this.prisma.recurringTemplate.findMany({
      where: { isActive: true, nextRunDate: { lte: now }, ...(workspaceId ? { workspaceId } : {}) },
    });
    let posted = 0;
    for (const original of templates) {
      let template: RecurringTemplate = original;
      for (let i = 0; i < MAX_CATCH_UP && template.nextRunDate <= now; i++) {
        try {
          const result = await this.postRun(template, 'AUTO', await this.autoUser(template));
          if (result) posted++;
          template = await this.prisma.recurringTemplate.findUniqueOrThrow({ where: { id: template.id } });
        } catch (error) {
          this.logger.error(`Recurring template ${template.id} could not run: ${(error as Error).message}`);
          break;
        }
      }
    }
    return posted;
  }

  /** The newest runs (auto and manual) with their template's name, for the Recurring tab. */
  async listRuns(workspaceId: string, take = 50) {
    const runs = await this.prisma.recurringRun.findMany({
      where: { workspaceId },
      include: { template: { select: { name: true, entryType: true, amount: true } } },
      orderBy: { createdAt: 'desc' },
      take,
    });
    return runs.map(({ template, ...run }) => ({
      ...run,
      templateName: template.name,
      entryType: template.entryType,
      amount: Money.from(template.amount.toString()).toFixed(4),
    }));
  }

  /** Auto runs are posted in the name of whoever set the template up, else the workspace owner. */
  private async autoUser(template: RecurringTemplate): Promise<string> {
    if (template.createdByUserId) return template.createdByUserId;
    const owner = await this.prisma.workspaceMembership.findFirst({ where: { workspaceId: template.workspaceId, role: 'OWNER' } });
    return owner?.userId ?? 'system';
  }

  /**
   * Posts one due date: claims it first (the unique run row), then posts the
   * entry and moves the template to its next date. A claim that already
   * exists means another run got there first: nothing is posted twice.
   */
  private async postRun(template: RecurringTemplate, mode: RecurringRunMode, userId: string) {
    const dueDate = template.nextRunDate;
    let run;
    try {
      run = await this.prisma.recurringRun.create({ data: { workspaceId: template.workspaceId, templateId: template.id, dueDate, mode } });
    } catch (error) {
      if (!isUniqueViolation(error)) throw error;
      // Already posted: make sure the template has moved past this date.
      await this.prisma.recurringTemplate.updateMany({ where: { id: template.id, nextRunDate: dueDate }, data: { nextRunDate: this.advance(dueDate, template.frequency) } });
      return null;
    }
    try {
      const label = mode === 'AUTO' ? 'Auto' : 'Manual';
      const entry = await this.ledger.postEntry({
        workspaceId: template.workspaceId,
        entryType: template.entryType,
        createdByUserId: userId,
        memo: `${template.memo ?? template.name} (${label}, due ${dueDate.toISOString().slice(0, 10)})`,
        contactId: template.contactId ?? undefined,
        lines: [
          { accountId: template.toAccountId, amount: template.amount.toString() },
          { accountId: template.fromAccountId, amount: `-${template.amount.toString()}` },
        ],
      });
      await this.prisma.recurringRun.update({ where: { id: run.id }, data: { journalEntryId: entry.id } });
      await this.prisma.recurringTemplate.update({ where: { id: template.id }, data: { nextRunDate: this.advance(dueDate, template.frequency) } });
      return { entry, run };
    } catch (error) {
      // Not posted: free the due date so the next pass can try again.
      await this.prisma.recurringRun.delete({ where: { id: run.id } });
      throw error;
    }
  }

  private async require(workspaceId: string, templateId: string) {
    const template = await this.prisma.recurringTemplate.findUnique({ where: { id: templateId } });
    if (!template || template.workspaceId !== workspaceId) {
      throw new NotFoundException('Recurring template not found');
    }
    return template;
  }

  private advance(from: Date, frequency: RecurrenceFrequency): Date {
    const next = new Date(from);
    switch (frequency) {
      case 'DAILY':
        next.setDate(next.getDate() + 1);
        break;
      case 'WEEKLY':
        next.setDate(next.getDate() + 7);
        break;
      case 'MONTHLY':
        next.setMonth(next.getMonth() + 1);
        break;
      case 'YEARLY':
        next.setFullYear(next.getFullYear() + 1);
        break;
    }
    return next;
  }
}
