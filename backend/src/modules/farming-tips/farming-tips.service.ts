import { Injectable, NotFoundException } from '@nestjs/common';
import type { TipCategory } from '@prisma/client';
import { PrismaService } from '../../prisma/prisma.service.js';
import type { CreateTipDto } from './dto/create-tip.dto.js';
import type { UpdateTipDto } from './dto/update-tip.dto.js';

const CATEGORIES: TipCategory[] = ['GOAT_FARM', 'DAIRY_FARM', 'AGRICULTURE'];

@Injectable()
export class FarmingTipsService {
  constructor(private readonly prisma: PrismaService) {}

  /** "Top 3 Businesses": the newest active tip per category — never fewer than what's actually been curated, never fabricated. */
  async topThree(workspaceId: string) {
    const tips = await Promise.all(
      CATEGORIES.map((category) =>
        this.prisma.farmingTip.findFirst({
          where: { workspaceId, category, isActive: true },
          orderBy: { createdAt: 'desc' },
        }),
      ),
    );
    return tips.filter((t) => t !== null);
  }

  /** Every tip (active or not) — the admin management list. */
  async list(workspaceId: string) {
    return this.prisma.farmingTip.findMany({ where: { workspaceId }, orderBy: [{ category: 'asc' }, { createdAt: 'desc' }] });
  }

  async create(workspaceId: string, dto: CreateTipDto) {
    return this.prisma.farmingTip.create({ data: { workspaceId, ...dto } });
  }

  async update(workspaceId: string, tipId: string, dto: UpdateTipDto) {
    await this.requireTip(workspaceId, tipId);
    return this.prisma.farmingTip.update({ where: { id: tipId }, data: dto });
  }

  async remove(workspaceId: string, tipId: string) {
    await this.requireTip(workspaceId, tipId);
    await this.prisma.farmingTip.delete({ where: { id: tipId } });
  }

  private async requireTip(workspaceId: string, tipId: string) {
    const tip = await this.prisma.farmingTip.findFirst({ where: { id: tipId, workspaceId } });
    if (!tip) throw new NotFoundException('Tip not found');
    return tip;
  }
}
