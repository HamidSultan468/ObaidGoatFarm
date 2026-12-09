import { ConflictException } from '@nestjs/common';
import { describe, expect, it, vi } from 'vitest';
import { AnimalsService } from './animals.service.js';

function build(counts: { journal: number; breed: number; kids: number; files: number }) {
  const tx = vi.fn().mockResolvedValue([]);
  const prisma = {
    animal: { findFirst: vi.fn().mockResolvedValue({ id: 'a1', workspaceId: 'w1' }), findUnique: vi.fn().mockResolvedValue({ id: 'a1', workspaceId: 'w1' }), count: vi.fn().mockResolvedValue(counts.kids), delete: vi.fn() },
    journalEntry: { count: vi.fn().mockResolvedValue(counts.journal) },
    breedingRecord: { count: vi.fn().mockResolvedValue(counts.breed) },
    attachment: { count: vi.fn().mockResolvedValue(counts.files) },
    animalHealthRecord: { deleteMany: vi.fn() },
    animalWeightRecord: { deleteMany: vi.fn() },
    milkRecord: { deleteMany: vi.fn() },
    $transaction: tx,
  };
  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  const service = new AnimalsService(prisma as any);
  return { service, prisma, tx };
}

describe('AnimalsService.remove', () => {
  it('deletes an animal entered by mistake together with its own health/weight/milk records', async () => {
    const { service, tx } = build({ journal: 0, breed: 0, kids: 0, files: 0 });
    await service.remove('w1', 'a1');
    expect(tx).toHaveBeenCalledTimes(1);
  });

  for (const [name, counts] of [
    ['money recorded against it', { journal: 1, breed: 0, kids: 0, files: 0 }],
    ['breeding history', { journal: 0, breed: 1, kids: 0, files: 0 }],
    ['offspring', { journal: 0, breed: 0, kids: 2, files: 0 }],
    ['documents', { journal: 0, breed: 0, kids: 0, files: 1 }],
  ] as const) {
    it(`refuses when the animal has ${name}`, async () => {
      const { service, tx } = build(counts);
      await expect(service.remove('w1', 'a1')).rejects.toBeInstanceOf(ConflictException);
      expect(tx).not.toHaveBeenCalled();
    });
  }
});
