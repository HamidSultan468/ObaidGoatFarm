import { BadRequestException, NotFoundException } from '@nestjs/common';
import { describe, expect, it, vi } from 'vitest';
import { FeedLogsService } from './feed-logs.service.js';
import { feedTotals, weekStart } from './feed-logs.util.js';

function build() {
  const prisma = {
    animal: { findFirst: vi.fn().mockResolvedValue({ id: 'a1' }) },
    feedLog: {
      create: vi.fn().mockImplementation(({ data }) => Promise.resolve({ id: 'f1', ...data, animal: null })),
      findMany: vi.fn().mockResolvedValue([]),
      findFirst: vi.fn().mockResolvedValue({ id: 'f1', workspaceId: 'w1', animalId: 'a1', groupName: null }),
      update: vi.fn().mockImplementation(({ data }) => Promise.resolve({ id: 'f1', quantityKg: '5', ...data })),
      delete: vi.fn().mockResolvedValue({}),
    },
  };
  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  return { service: new FeedLogsService(prisma as any), prisma };
}

const base = { logDate: '2026-12-09', feedType: ' Wanda ', quantityKg: '12.5', givenBy: ' Ali ' };

describe('FeedLogsService', () => {
  it('records a feeding for one goat with an exact 2-place quantity', async () => {
    const { service, prisma } = build();
    const row = await service.create('w1', 'u1', { ...base, animalId: 'a1' });
    const data = prisma.feedLog.create.mock.calls[0][0].data;
    expect(data).toMatchObject({ workspaceId: 'w1', animalId: 'a1', groupName: null, feedType: 'Wanda', givenBy: 'Ali', quantityKg: '12.50', createdById: 'u1' });
    expect(row.quantityKg).toBe('12.50');
    expect(prisma.animal.findFirst).toHaveBeenCalledWith({ where: { id: 'a1', workspaceId: 'w1' } });
  });

  it('records a feeding for a group', async () => {
    const { service, prisma } = build();
    await service.create('w1', 'u1', { ...base, groupName: ' Kids pen ' });
    expect(prisma.feedLog.create.mock.calls[0][0].data).toMatchObject({ animalId: null, groupName: 'Kids pen' });
    expect(prisma.animal.findFirst).not.toHaveBeenCalled();
  });

  it('needs exactly one of a goat or a group, and a goat of this workspace', async () => {
    const { service, prisma } = build();
    await expect(service.create('w1', 'u1', { ...base })).rejects.toBeInstanceOf(BadRequestException);
    await expect(service.create('w1', 'u1', { ...base, animalId: 'a1', groupName: 'Pen' })).rejects.toBeInstanceOf(BadRequestException);
    prisma.animal.findFirst.mockResolvedValueOnce(null);
    await expect(service.create('w1', 'u1', { ...base, animalId: 'other' })).rejects.toBeInstanceOf(BadRequestException);
    expect(prisma.feedLog.create).not.toHaveBeenCalled();
  });

  it('filters by goat and date range, scoped to the workspace', async () => {
    const { service, prisma } = build();
    await service.findAll('w1', { animalId: 'a1', from: '2026-12-01', to: '2026-12-09T23:59:59Z' });
    const where = prisma.feedLog.findMany.mock.calls[0][0].where;
    expect(where.workspaceId).toBe('w1');
    expect(where.animalId).toBe('a1');
    expect(where.logDate.gte).toEqual(new Date('2026-12-01'));
    expect(where.logDate.lte).toEqual(new Date('2026-12-09T23:59:59Z'));
  });

  it('switches an entry from a goat to a group on edit', async () => {
    const { service, prisma } = build();
    await service.update('w1', 'f1', { animalId: null, groupName: 'Whole herd', quantityKg: '3' });
    expect(prisma.feedLog.update.mock.calls[0][0].data).toMatchObject({ animalId: null, groupName: 'Whole herd', quantityKg: '3.00' });
  });

  it('answers 404 for an entry of another workspace', async () => {
    const { service, prisma } = build();
    prisma.feedLog.findFirst.mockResolvedValue(null);
    await expect(service.update('w2', 'f1', { feedType: 'Hay' })).rejects.toBeInstanceOf(NotFoundException);
    await expect(service.remove('w2', 'f1')).rejects.toBeInstanceOf(NotFoundException);
    expect(prisma.feedLog.delete).not.toHaveBeenCalled();
  });

  it('sums the feed per day and per week', async () => {
    const { service, prisma } = build();
    prisma.feedLog.findMany.mockResolvedValue([
      { logDate: new Date('2026-12-07T08:00:00Z'), quantityKg: '2.25' },
      { logDate: new Date('2026-12-07T18:00:00Z'), quantityKg: '1.75' },
      { logDate: new Date('2026-12-09T08:00:00Z'), quantityKg: '3' },
    ]);
    const daily = await service.summary('w1', { by: 'day' });
    expect(daily).toMatchObject({ totalKg: '7.00', entries: 3 });
    expect(daily.periods).toEqual([
      { period: '2026-12-09', totalKg: '3.00', entries: 1 },
      { period: '2026-12-07', totalKg: '4.00', entries: 2 },
    ]);
    const weekly = await service.summary('w1', { by: 'week' });
    expect(weekly.periods).toEqual([{ period: '2026-12-07', totalKg: '7.00', entries: 3 }]);
  });
});

describe('feed totals', () => {
  it('weeks start on Monday', () => {
    expect(weekStart(new Date('2026-12-13T10:00:00Z'))).toBe('2026-12-07'); // Sunday
    expect(weekStart(new Date('2026-12-07T00:00:00Z'))).toBe('2026-12-07'); // Monday
  });

  it('adds exactly (no float drift)', () => {
    const rows = Array.from({ length: 10 }, () => ({ logDate: new Date('2026-12-09'), quantityKg: '0.10' }));
    expect(feedTotals(rows, 'day')[0].totalKg).toBe('1.00');
  });
});
