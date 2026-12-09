import { BadRequestException, NotFoundException, PayloadTooLargeException } from '@nestjs/common';
import { describe, expect, it, vi } from 'vitest';
import { BrandingService } from './branding.service.js';

const PNG = Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 1, 2, 3, 4]);
const PDF = Buffer.from('%PDF-1.4 hello');

function build() {
  const prisma = {
    workspace: {
      findUniqueOrThrow: vi.fn().mockResolvedValue({ monogram: 'CSF' }),
      update: vi.fn().mockResolvedValue({}),
    },
    brandingAsset: {
      findMany: vi.fn().mockResolvedValue([]),
      findUnique: vi.fn().mockResolvedValue(null),
      upsert: vi.fn().mockResolvedValue({}),
      deleteMany: vi.fn().mockResolvedValue({ count: 1 }),
    },
  };
  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  return { service: new BrandingService(prisma as any), prisma };
}

const file = (buffer: Buffer, size = buffer.length) => ({ originalname: 'a.png', size, buffer });

describe('BrandingService', () => {
  it('stores a PNG in its slot, scoped to the workspace', async () => {
    const { service, prisma } = build();
    await service.upload('w1', 'logo', file(PNG));
    const call = prisma.brandingAsset.upsert.mock.calls[0][0];
    expect(call.where).toEqual({ workspaceId_slot: { workspaceId: 'w1', slot: 'logo' } });
    expect(call.create.mimeType).toBe('image/png');
  });

  it('rejects anything that is not a JPEG / PNG / WEBP picture', async () => {
    const { service, prisma } = build();
    await expect(service.upload('w1', 'logo', file(PDF))).rejects.toBeInstanceOf(BadRequestException);
    expect(prisma.brandingAsset.upsert).not.toHaveBeenCalled();
  });

  it('rejects a picture over 1 MB, an empty upload and an unknown slot', async () => {
    const { service } = build();
    await expect(service.upload('w1', 'logo', file(PNG, 2 * 1024 * 1024))).rejects.toBeInstanceOf(PayloadTooLargeException);
    await expect(service.upload('w1', 'logo', undefined)).rejects.toBeInstanceOf(BadRequestException);
    await expect(service.upload('w1', 'banner', file(PNG))).rejects.toBeInstanceOf(BadRequestException);
  });

  it('answers 404 when a slot has no custom picture', async () => {
    const { service } = build();
    await expect(service.read('w1', 'hero')).rejects.toBeInstanceOf(NotFoundException);
  });

  it('upper-cases the monogram and clears it when empty', async () => {
    const { service, prisma } = build();
    await service.setMonogram('w1', ' cs ');
    expect(prisma.workspace.update).toHaveBeenLastCalledWith({ where: { id: 'w1' }, data: { monogram: 'CS' } });
    await service.setMonogram('w1', '');
    expect(prisma.workspace.update).toHaveBeenLastCalledWith({ where: { id: 'w1' }, data: { monogram: null } });
  });
});
