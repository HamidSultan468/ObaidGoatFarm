import { BadRequestException, NotFoundException } from '@nestjs/common';
import { describe, expect, it, vi } from 'vitest';
import { MilkRecordsService } from './milk-records.service.js';

const record = { id: 'r1', workspaceId: 'w1', animalId: 'a1', recordDate: new Date('2026-12-10'), quantityL: '2.5', notes: 'old' };

const build = (existing: object | null = record, animal: object | null = { id: 'a2' }) => {
  const prisma = {
    milkRecord: {
      findFirst: vi.fn().mockResolvedValue(existing),
      update: vi.fn().mockImplementation(({ data }) => Promise.resolve({ ...record, ...data, quantityL: data.quantityL ?? record.quantityL })),
      delete: vi.fn().mockResolvedValue({}),
    },
    animal: { findFirst: vi.fn().mockResolvedValue(animal) },
  };
  return { service: new MilkRecordsService(prisma as never), prisma };
};

describe('milk record edit', () => {
  it('changes only what is sent, with the quantity as an exact 2-place decimal', async () => {
    const { service, prisma } = build();
    const result = await service.update('w1', 'r1', { quantityL: '3.4' });
    expect(prisma.milkRecord.update.mock.calls[0][0].data).toMatchObject({ quantityL: '3.40' });
    expect(prisma.milkRecord.update.mock.calls[0][0].data.animalId).toBeUndefined();
    expect(result.quantityL).toBe('3.40');
  });

  it('an empty note clears the notes; a new animal must belong to the workspace', async () => {
    const { service, prisma } = build();
    await service.update('w1', 'r1', { notes: '  ', animalId: 'a2' });
    expect(prisma.milkRecord.update.mock.calls[0][0].data).toMatchObject({ notes: null, animalId: 'a2' });
    const other = build(record, null);
    await expect(other.service.update('w1', 'r1', { animalId: 'a9' })).rejects.toBeInstanceOf(BadRequestException);
  });

  it('a record of another workspace is not found', async () => {
    const { service } = build(null);
    await expect(service.update('w1', 'nope', { quantityL: '1' })).rejects.toBeInstanceOf(NotFoundException);
  });
});
