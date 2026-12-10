import { Prisma } from '@prisma/client';
import { describe, expect, it, vi } from 'vitest';
import { RecurringService } from './recurring.service.js';

type T = {
  id: string;
  workspaceId: string;
  name: string;
  memo: string | null;
  entryType: 'EXPENSE';
  fromAccountId: string;
  toAccountId: string;
  contactId: string | null;
  amount: string;
  frequency: 'MONTHLY' | 'DAILY';
  nextRunDate: Date;
  isActive: boolean;
  createdByUserId: string | null;
};

function build(templates: T[]) {
  const store = new Map(templates.map((t) => [t.id, { ...t }]));
  const runs: { id: string; templateId: string; dueDate: Date; mode: string }[] = [];
  const prisma = {
    recurringTemplate: {
      findMany: vi.fn().mockImplementation(({ where }) =>
        Promise.resolve([...store.values()].filter((t) => t.isActive && t.nextRunDate <= where.nextRunDate.lte && (!where.workspaceId || t.workspaceId === where.workspaceId))),
      ),
      findUniqueOrThrow: vi.fn().mockImplementation(({ where }) => Promise.resolve({ ...store.get(where.id) })),
      findUnique: vi.fn().mockImplementation(({ where }) => Promise.resolve(store.get(where.id) ?? null)),
      update: vi.fn().mockImplementation(({ where, data }) => {
        Object.assign(store.get(where.id)!, data);
        return Promise.resolve(store.get(where.id));
      }),
      updateMany: vi.fn().mockImplementation(({ where, data }) => {
        const t = store.get(where.id);
        if (t && t.nextRunDate.getTime() === where.nextRunDate.getTime()) Object.assign(t, data);
        return Promise.resolve({ count: 1 });
      }),
    },
    recurringRun: {
      create: vi.fn().mockImplementation(({ data }) => {
        if (runs.some((r) => r.templateId === data.templateId && r.dueDate.getTime() === data.dueDate.getTime())) {
          return Promise.reject(new Prisma.PrismaClientKnownRequestError('dup', { code: 'P2002', clientVersion: 'test' }));
        }
        const run = { id: `r${runs.length + 1}`, ...data };
        runs.push(run);
        return Promise.resolve(run);
      }),
      update: vi.fn().mockResolvedValue({}),
      delete: vi.fn().mockImplementation(({ where }) => {
        runs.splice(runs.findIndex((r) => r.id === where.id), 1);
        return Promise.resolve({});
      }),
    },
    workspaceMembership: { findFirst: vi.fn().mockResolvedValue({ userId: 'owner-1' }) },
  };
  const ledger = { postEntry: vi.fn().mockImplementation(() => Promise.resolve({ id: `e${ledger.postEntry.mock.calls.length}` })) };
  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  return { service: new RecurringService(prisma as any, ledger as any), prisma, ledger, store, runs };
}

const rent = (overrides: Partial<T> = {}): T => ({
  id: 't1',
  workspaceId: 'w1',
  name: 'Shop rent',
  memo: null,
  entryType: 'EXPENSE',
  fromAccountId: 'bank',
  toAccountId: 'rent',
  contactId: null,
  amount: '15000.0000',
  frequency: 'MONTHLY',
  nextRunDate: new Date('2026-12-01T00:00:00Z'),
  isActive: true,
  createdByUserId: 'u1',
  ...overrides,
});

describe('recurring auto-run', () => {
  it('posts a due template on its own, marked Auto, and moves it to the next month', async () => {
    const { service, ledger, store, runs } = build([rent()]);
    const posted = await service.runDue(undefined, new Date('2026-12-09T10:00:00Z'));
    expect(posted).toBe(1);
    const entry = ledger.postEntry.mock.calls[0][0];
    expect(entry.memo).toBe('Shop rent (Auto, due 2026-12-01)');
    expect(entry.createdByUserId).toBe('u1');
    expect(entry.lines).toEqual([
      { accountId: 'rent', amount: '15000.0000' },
      { accountId: 'bank', amount: '-15000.0000' },
    ]);
    expect(runs[0]).toMatchObject({ templateId: 't1', mode: 'AUTO' });
    expect(store.get('t1')!.nextRunDate.toISOString().slice(0, 10)).toBe('2027-01-01');
  });

  it('catches up every missed period, and nothing that is not yet due', async () => {
    const { service, ledger, store } = build([rent({ nextRunDate: new Date('2026-09-01T00:00:00Z') })]);
    expect(await service.runDue(undefined, new Date('2026-12-09T10:00:00Z'))).toBe(4); // Sep, Oct, Nov, Dec
    expect(ledger.postEntry).toHaveBeenCalledTimes(4);
    expect(store.get('t1')!.nextRunDate.toISOString().slice(0, 10)).toBe('2027-01-01');
  });

  it('never posts a due date twice (a second pass, or a run that got there first)', async () => {
    const { service, ledger } = build([rent()]);
    const now = new Date('2026-12-09T10:00:00Z');
    await service.runDue('w1', now);
    expect(await service.runDue('w1', now)).toBe(0);
    expect(ledger.postEntry).toHaveBeenCalledTimes(1);
  });

  it('a claim that already exists posts nothing and moves the template on', async () => {
    const { service, ledger, store, runs } = build([rent()]);
    runs.push({ id: 'old', templateId: 't1', dueDate: new Date('2026-12-01T00:00:00Z'), mode: 'MANUAL' });
    expect(await service.runDue(undefined, new Date('2026-12-09T10:00:00Z'))).toBe(0);
    expect(ledger.postEntry).not.toHaveBeenCalled();
    expect(store.get('t1')!.nextRunDate.toISOString().slice(0, 10)).toBe('2027-01-01');
  });

  it('a failed posting frees the due date and the other templates still run', async () => {
    const { service, ledger, runs, store } = build([rent(), rent({ id: 't2', name: 'Fodder' })]);
    ledger.postEntry.mockRejectedValueOnce(new Error('ledger down'));
    const posted = await service.runDue(undefined, new Date('2026-12-09T10:00:00Z'));
    expect(posted).toBe(1);
    expect(runs.map((r) => r.templateId)).toEqual(['t2']);
    expect(store.get('t1')!.nextRunDate.toISOString().slice(0, 10)).toBe('2026-12-01'); // still due, retried next pass
  });

  it('posts in the owner\'s name when the creator is unknown, and only for the asked workspace', async () => {
    const { service, ledger } = build([rent({ createdByUserId: null }), rent({ id: 't9', workspaceId: 'w2' })]);
    await service.runDue('w1', new Date('2026-12-09T10:00:00Z'));
    expect(ledger.postEntry).toHaveBeenCalledTimes(1);
    expect(ledger.postEntry.mock.calls[0][0]).toMatchObject({ workspaceId: 'w1', createdByUserId: 'owner-1' });
  });

  it('Run now still works and is recorded as a manual run', async () => {
    const { service, ledger, runs } = build([rent({ nextRunDate: new Date('2027-03-01T00:00:00Z') })]);
    await service.runNow('w1', 't1', 'u7');
    expect(ledger.postEntry.mock.calls[0][0]).toMatchObject({ createdByUserId: 'u7', memo: 'Shop rent (Manual, due 2027-03-01)' });
    expect(runs[0].mode).toBe('MANUAL');
  });
});
