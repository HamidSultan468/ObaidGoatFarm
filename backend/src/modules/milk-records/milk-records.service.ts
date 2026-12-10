import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { Money } from '../../common/money/money.js';
import { PrismaService } from '../../prisma/prisma.service.js';
import type { CreateMilkRecordDto } from './dto/create-milk-record.dto.js';
import type { ListMilkRecordsQueryDto } from './dto/list-milk-records-query.dto.js';
import type { UpdateMilkRecordDto } from './dto/update-milk-record.dto.js';

/** Prisma's Decimal JSON serialization strips trailing zeros (DECISIONS.md D046) — every response goes through this so `quantityL` is always exactly 2 decimal places. */
const withExactQuantity = <T extends { quantityL: { toString(): string } }>(record: T) => ({
  ...record,
  quantityL: Money.from(record.quantityL.toString()).toFixed(2),
});

@Injectable()
export class MilkRecordsService {
  constructor(private readonly prisma: PrismaService) {}

  async create(workspaceId: string, dto: CreateMilkRecordDto) {
    const animal = await this.prisma.animal.findFirst({ where: { id: dto.animalId, workspaceId } });
    if (!animal) {
      throw new BadRequestException('Invalid animal');
    }
    const record = await this.prisma.milkRecord.create({
      data: {
        workspaceId,
        animalId: dto.animalId,
        recordDate: new Date(dto.recordDate),
        quantityL: Money.from(dto.quantityL).toFixed(2),
        notes: dto.notes,
      },
    });
    return withExactQuantity(record);
  }

  async findAll(workspaceId: string, query: ListMilkRecordsQueryDto) {
    const records = await this.prisma.milkRecord.findMany({
      where: {
        workspaceId,
        animalId: query.animalId,
        recordDate: {
          gte: query.from ? new Date(query.from) : undefined,
          lte: query.to ? new Date(query.to) : undefined,
        },
      },
      include: { animal: { select: { id: true, tagNumber: true, name: true } } },
      orderBy: { recordDate: 'desc' },
    });
    return records.map(withExactQuantity);
  }

  /** Total liters per day over the given range — for the dashboard's "Avg L/Day" stat. */
  async summary(workspaceId: string, from: Date, to: Date) {
    const records = await this.prisma.milkRecord.findMany({
      where: { workspaceId, recordDate: { gte: from, lte: to } },
      select: { quantityL: true, recordDate: true },
    });
    const total = Money.sum(records.map((r) => Money.from(r.quantityL.toString())));
    const days = new Set(records.map((r) => r.recordDate.toISOString().slice(0, 10))).size;
    const avgPerDay = days > 0 ? total.toDecimal().dividedBy(days).toFixed(2) : '0.00';
    return { totalLiters: total.toFixed(2), averagePerDay: avgPerDay, recordCount: records.length, dayCount: days };
  }

  /** Corrects a record in place; the animal, when changed, must belong to this workspace. */
  async update(workspaceId: string, recordId: string, dto: UpdateMilkRecordDto) {
    const record = await this.prisma.milkRecord.findFirst({ where: { id: recordId, workspaceId } });
    if (!record) throw new NotFoundException('Milk record not found');
    if (dto.animalId && dto.animalId !== record.animalId) {
      const animal = await this.prisma.animal.findFirst({ where: { id: dto.animalId, workspaceId } });
      if (!animal) throw new BadRequestException('Invalid animal');
    }
    const updated = await this.prisma.milkRecord.update({
      where: { id: recordId },
      data: {
        animalId: dto.animalId,
        recordDate: dto.recordDate ? new Date(dto.recordDate) : undefined,
        quantityL: dto.quantityL ? Money.from(dto.quantityL).toFixed(2) : undefined,
        notes: dto.notes === undefined ? undefined : dto.notes.trim() === '' ? null : dto.notes,
      },
      include: { animal: { select: { id: true, tagNumber: true, name: true } } },
    });
    return withExactQuantity(updated);
  }

  async remove(workspaceId: string, recordId: string) {
    const record = await this.prisma.milkRecord.findFirst({ where: { id: recordId, workspaceId } });
    if (!record) throw new NotFoundException('Milk record not found');
    await this.prisma.milkRecord.delete({ where: { id: recordId } });
  }
}
