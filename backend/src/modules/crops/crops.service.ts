import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { Money } from '../../common/money/money.js';
import { PrismaService } from '../../prisma/prisma.service.js';
import type { CreateCropDto } from './dto/create-crop.dto.js';
import type { UpdateCropDto } from './dto/update-crop.dto.js';

/** Prisma's Decimal JSON serialization strips trailing zeros (DECISIONS.md D046) — every response goes through this. */
const withExactAmounts = <T extends { areaValue: { toString(): string }; yieldQuantity: { toString(): string } | null }>(crop: T) => ({
  ...crop,
  areaValue: Money.from(crop.areaValue.toString()).toFixed(4),
  yieldQuantity: crop.yieldQuantity ? Money.from(crop.yieldQuantity.toString()).toFixed(4) : null,
});

@Injectable()
export class CropsService {
  constructor(private readonly prisma: PrismaService) {}

  async create(workspaceId: string, dto: CreateCropDto) {
    if (dto.landParcelId) {
      await this.requireParcel(workspaceId, dto.landParcelId);
    }
    const crop = await this.prisma.crop.create({
      data: {
        workspaceId,
        landParcelId: dto.landParcelId,
        name: dto.name,
        areaValue: Money.from(dto.areaValue).toFixed(4),
        areaUnit: dto.areaUnit,
        status: dto.status,
        plantedDate: dto.plantedDate ? new Date(dto.plantedDate) : undefined,
        expectedHarvestDate: dto.expectedHarvestDate ? new Date(dto.expectedHarvestDate) : undefined,
      },
      include: { landParcel: { select: { id: true, name: true } } },
    });
    return withExactAmounts(crop);
  }

  async findAll(workspaceId: string, status?: string) {
    const crops = await this.prisma.crop.findMany({
      where: { workspaceId, status: status as never },
      include: { landParcel: { select: { id: true, name: true } } },
      orderBy: { createdAt: 'desc' },
    });
    return crops.map(withExactAmounts);
  }

  async findOne(workspaceId: string, cropId: string) {
    const crop = await this.prisma.crop.findFirst({ where: { id: cropId, workspaceId }, include: { landParcel: { select: { id: true, name: true } } } });
    if (!crop) throw new NotFoundException('Crop not found');
    return withExactAmounts(crop);
  }

  async update(workspaceId: string, cropId: string, dto: UpdateCropDto) {
    await this.findOne(workspaceId, cropId);
    if (dto.landParcelId) {
      await this.requireParcel(workspaceId, dto.landParcelId);
    }
    const crop = await this.prisma.crop.update({
      where: { id: cropId },
      data: {
        name: dto.name,
        landParcelId: dto.landParcelId,
        areaValue: dto.areaValue ? Money.from(dto.areaValue).toFixed(4) : undefined,
        areaUnit: dto.areaUnit,
        status: dto.status,
        plantedDate: dto.plantedDate ? new Date(dto.plantedDate) : undefined,
        expectedHarvestDate: dto.expectedHarvestDate ? new Date(dto.expectedHarvestDate) : undefined,
        harvestedDate: dto.harvestedDate ? new Date(dto.harvestedDate) : undefined,
        yieldQuantity: dto.yieldQuantity ? Money.from(dto.yieldQuantity).toFixed(4) : undefined,
        yieldUnit: dto.yieldUnit,
        notes: dto.notes,
      },
      include: { landParcel: { select: { id: true, name: true } } },
    });
    return withExactAmounts(crop);
  }

  async remove(workspaceId: string, cropId: string) {
    await this.findOne(workspaceId, cropId);
    await this.prisma.crop.delete({ where: { id: cropId } });
  }

  /** Dashboard's "Agriculture / Crops" stat card: active crop count + total area in acres. */
  async summary(workspaceId: string) {
    const crops = await this.prisma.crop.findMany({
      where: { workspaceId, status: { in: ['PLANTED', 'GROWING'] } },
      select: { areaUnit: true, areaValue: true },
    });
    return { activeCount: crops.length, crops };
  }

  private async requireParcel(workspaceId: string, parcelId: string) {
    const parcel = await this.prisma.landParcel.findFirst({ where: { id: parcelId, workspaceId } });
    if (!parcel) throw new BadRequestException('Invalid land parcel');
  }
}
