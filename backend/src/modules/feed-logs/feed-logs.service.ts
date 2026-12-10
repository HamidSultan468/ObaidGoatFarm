import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { Money } from '../../common/money/money.js';
import { PrismaService } from '../../prisma/prisma.service.js';
import type { CreateFeedLogDto, FeedSummaryQueryDto, ListFeedLogsQueryDto, UpdateFeedLogDto } from './dto/feed-log.dto.js';
import { feedTotals } from './feed-logs.util.js';

/** Prisma's Decimal JSON drops trailing zeros (DECISIONS.md D046): every response carries exactly 2 places. */
const exact = <T extends { quantityKg: { toString(): string } }>(row: T) => ({
  ...row,
  quantityKg: Money.from(row.quantityKg.toString()).toFixed(2),
});

const animalSelect = { select: { id: true, tagNumber: true, name: true } } as const;

const blankToNull = (value: string | null | undefined) => {
  const trimmed = value?.trim();
  return trimmed ? trimmed : null;
};

@Injectable()
export class FeedLogsService {
  constructor(private readonly prisma: PrismaService) {}

  /** Exactly one of a goat or a group; a goat must belong to this workspace. */
  private async target(workspaceId: string, animalId: string | null, groupName: string | null) {
    if ((animalId ? 1 : 0) + (groupName ? 1 : 0) !== 1) {
      throw new BadRequestException('Choose one goat or one group');
    }
    if (animalId) {
      const animal = await this.prisma.animal.findFirst({ where: { id: animalId, workspaceId } });
      if (!animal) throw new BadRequestException('Invalid animal');
    }
    return { animalId, groupName };
  }

  private where(workspaceId: string, query: ListFeedLogsQueryDto) {
    return {
      workspaceId,
      animalId: query.animalId,
      logDate: {
        gte: query.from ? new Date(query.from) : undefined,
        lte: query.to ? new Date(query.to) : undefined,
      },
    };
  }

  async create(workspaceId: string, userId: string, dto: CreateFeedLogDto) {
    const target = await this.target(workspaceId, dto.animalId ?? null, blankToNull(dto.groupName));
    const row = await this.prisma.feedLog.create({
      data: {
        workspaceId,
        ...target,
        logDate: new Date(dto.logDate),
        feedType: dto.feedType.trim(),
        quantityKg: Money.from(dto.quantityKg).toFixed(2),
        givenBy: dto.givenBy.trim(),
        notes: blankToNull(dto.notes),
        createdById: userId,
      },
      include: { animal: animalSelect },
    });
    return exact(row);
  }

  async findAll(workspaceId: string, query: ListFeedLogsQueryDto) {
    const rows = await this.prisma.feedLog.findMany({
      where: this.where(workspaceId, query),
      include: { animal: animalSelect },
      orderBy: [{ logDate: 'desc' }, { createdAt: 'desc' }],
    });
    return rows.map(exact);
  }

  /** Feed used per day or per week over the same filters as the list. */
  async summary(workspaceId: string, query: FeedSummaryQueryDto) {
    const rows = await this.prisma.feedLog.findMany({
      where: this.where(workspaceId, query),
      select: { logDate: true, quantityKg: true },
    });
    const totals = feedTotals(rows, query.by ?? 'day');
    const totalKg = Money.sum(rows.map((r) => Money.from(r.quantityKg.toString()))).toFixed(2);
    return { by: query.by ?? 'day', totalKg, entries: rows.length, periods: totals };
  }

  async update(workspaceId: string, id: string, dto: UpdateFeedLogDto) {
    const existing = await this.prisma.feedLog.findFirst({ where: { id, workspaceId } });
    if (!existing) throw new NotFoundException('Feed log not found');
    const animalId = dto.animalId !== undefined ? dto.animalId : existing.animalId;
    const groupName = dto.groupName !== undefined ? blankToNull(dto.groupName) : existing.groupName;
    const target = await this.target(workspaceId, animalId, groupName);
    const row = await this.prisma.feedLog.update({
      where: { id },
      data: {
        ...target,
        logDate: dto.logDate ? new Date(dto.logDate) : undefined,
        feedType: dto.feedType?.trim(),
        quantityKg: dto.quantityKg ? Money.from(dto.quantityKg).toFixed(2) : undefined,
        givenBy: dto.givenBy?.trim(),
        notes: dto.notes !== undefined ? blankToNull(dto.notes) : undefined,
      },
      include: { animal: animalSelect },
    });
    return exact(row);
  }

  async remove(workspaceId: string, id: string) {
    const existing = await this.prisma.feedLog.findFirst({ where: { id, workspaceId } });
    if (!existing) throw new NotFoundException('Feed log not found');
    await this.prisma.feedLog.delete({ where: { id } });
  }
}
