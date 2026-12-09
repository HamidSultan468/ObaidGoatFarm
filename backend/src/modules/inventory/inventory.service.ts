import { Injectable, NotFoundException } from '@nestjs/common';
import { Money } from '../../common/money/money.js';
import { PrismaService } from '../../prisma/prisma.service.js';
import type { CreateInventoryItemDto } from './dto/create-inventory-item.dto.js';
import type { UpdateInventoryItemDto } from './dto/update-inventory-item.dto.js';

/** Prisma's Decimal JSON serialization strips trailing zeros (DECISIONS.md D046) — every response goes through this. */
const withExactQuantities = <T extends { quantity: { toString(): string }; lowStockThreshold: { toString(): string } }>(item: T) => ({
  ...item,
  quantity: Money.from(item.quantity.toString()).toFixed(3),
  lowStockThreshold: Money.from(item.lowStockThreshold.toString()).toFixed(3),
});

@Injectable()
export class InventoryService {
  constructor(private readonly prisma: PrismaService) {}

  async create(workspaceId: string, dto: CreateInventoryItemDto) {
    const item = await this.prisma.inventoryItem.create({
      data: {
        workspaceId,
        name: dto.name,
        category: dto.category,
        quantity: Money.from(dto.quantity).toFixed(3),
        unit: dto.unit,
        lowStockThreshold: Money.from(dto.lowStockThreshold ?? '0').toFixed(3),
        notes: dto.notes,
      },
    });
    return withExactQuantities(item);
  }

  async findAll(workspaceId: string) {
    const items = await this.prisma.inventoryItem.findMany({ where: { workspaceId }, orderBy: { name: 'asc' } });
    return items.map(withExactQuantities);
  }

  /** Dashboard's "Low Stock Alert" — every item at or below its threshold. */
  async lowStock(workspaceId: string) {
    const items = await this.prisma.inventoryItem.findMany({ where: { workspaceId } });
    return items.filter((item) => item.quantity.lte(item.lowStockThreshold)).map(withExactQuantities);
  }

  async findOne(workspaceId: string, itemId: string) {
    const item = await this.prisma.inventoryItem.findFirst({ where: { id: itemId, workspaceId } });
    if (!item) throw new NotFoundException('Inventory item not found');
    return withExactQuantities(item);
  }

  async update(workspaceId: string, itemId: string, dto: UpdateInventoryItemDto) {
    await this.findOne(workspaceId, itemId);
    const item = await this.prisma.inventoryItem.update({
      where: { id: itemId },
      data: {
        name: dto.name,
        category: dto.category,
        quantity: dto.quantity ? Money.from(dto.quantity).toFixed(3) : undefined,
        unit: dto.unit,
        lowStockThreshold: dto.lowStockThreshold ? Money.from(dto.lowStockThreshold).toFixed(3) : undefined,
        notes: dto.notes,
      },
    });
    return withExactQuantities(item);
  }

  async remove(workspaceId: string, itemId: string) {
    await this.findOne(workspaceId, itemId);
    await this.prisma.inventoryItem.delete({ where: { id: itemId } });
  }
}
