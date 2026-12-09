import { BadRequestException, Injectable, NotFoundException, PayloadTooLargeException } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service.js';
import { sniffMimeType } from '../documents/file-type.util.js';
import { BRANDING_SLOTS, MAX_BRANDING_BYTES, type BrandingSlot } from './dto/branding.dto.js';

export interface BrandingFile {
  originalname: string;
  size: number;
  buffer: Buffer;
}

const IMAGE_TYPES = new Set(['image/jpeg', 'image/png', 'image/webp']);

@Injectable()
export class BrandingService {
  constructor(private readonly prisma: PrismaService) {}

  private assertSlot(slot: string): asserts slot is BrandingSlot {
    if (!(BRANDING_SLOTS as readonly string[]).includes(slot)) {
      throw new BadRequestException(`Unknown picture slot "${slot}"`);
    }
  }

  /** Which slots have a custom picture (and when it last changed) plus the monogram text. */
  async overview(workspaceId: string) {
    const [workspace, assets] = await Promise.all([
      this.prisma.workspace.findUniqueOrThrow({ where: { id: workspaceId }, select: { monogram: true } }),
      this.prisma.brandingAsset.findMany({ where: { workspaceId }, select: { slot: true, updatedAt: true, sizeBytes: true } }),
    ]);
    return {
      monogram: workspace.monogram,
      slots: Object.fromEntries(assets.map((a) => [a.slot, { updatedAt: a.updatedAt, sizeBytes: a.sizeBytes }])),
    };
  }

  async upload(workspaceId: string, slot: string, file?: BrandingFile) {
    this.assertSlot(slot);
    if (!file || file.size === 0) throw new BadRequestException('A non-empty picture is required');
    if (file.size > MAX_BRANDING_BYTES) throw new PayloadTooLargeException('Pictures may be at most 1 MB');
    const mimeType = sniffMimeType(file.buffer);
    if (!mimeType || !IMAGE_TYPES.has(mimeType)) {
      throw new BadRequestException('Only JPEG, PNG or WEBP pictures are allowed');
    }
    const data = new Uint8Array(file.buffer);
    await this.prisma.brandingAsset.upsert({
      where: { workspaceId_slot: { workspaceId, slot } },
      create: { workspaceId, slot, mimeType, sizeBytes: file.size, data },
      update: { mimeType, sizeBytes: file.size, data },
    });
    return this.overview(workspaceId);
  }

  async read(workspaceId: string, slot: string) {
    this.assertSlot(slot);
    const asset = await this.prisma.brandingAsset.findUnique({ where: { workspaceId_slot: { workspaceId, slot } } });
    if (!asset) throw new NotFoundException('No custom picture for this slot');
    return { mimeType: asset.mimeType, content: Buffer.from(asset.data) };
  }

  async remove(workspaceId: string, slot: string) {
    this.assertSlot(slot);
    await this.prisma.brandingAsset.deleteMany({ where: { workspaceId, slot } });
    return this.overview(workspaceId);
  }

  async setMonogram(workspaceId: string, monogram: string) {
    const value = monogram.trim().toUpperCase();
    await this.prisma.workspace.update({ where: { id: workspaceId }, data: { monogram: value === '' ? null : value } });
    return this.overview(workspaceId);
  }
}
