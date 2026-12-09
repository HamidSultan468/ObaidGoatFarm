import { BadRequestException, NotFoundException } from '@nestjs/common';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import type { PrismaService } from '../../../prisma/prisma.service.js';
import { LedgerService } from './ledger.service.js';

const WORKSPACE = 'ws-1';
const USER = 'user-1';

function createPrismaMock() {
  return {
    workspace: { findUniqueOrThrow: vi.fn().mockResolvedValue({ id: WORKSPACE, approvalThreshold: null }) },
    account: { count: vi.fn().mockResolvedValue(2) },
    contact: { count: vi.fn().mockResolvedValue(1) },
    animal: { count: vi.fn().mockResolvedValue(1) },
    landParcel: { count: vi.fn().mockResolvedValue(1) },
    journalEntry: {
      create: vi.fn().mockImplementation(async ({ data }) => ({ id: 'new-entry', ...data })),
      findUnique: vi.fn(),
    },
  };
}

type PrismaMock = ReturnType<typeof createPrismaMock>;

function createService(prisma: PrismaMock): LedgerService {
  return new LedgerService(prisma as unknown as PrismaService);
}

const balancedLines = [
  { accountId: 'acc-cash', amount: '100.00' },
  { accountId: 'acc-income', amount: '-100.00' },
];

describe('LedgerService.postEntry', () => {
  let prisma: PrismaMock;
  let service: LedgerService;

  beforeEach(() => {
    prisma = createPrismaMock();
    service = createService(prisma);
  });

  it('posts a balanced entry immediately when no approval threshold is set', async () => {
    await service.postEntry({ workspaceId: WORKSPACE, entryType: 'EXPENSE', lines: balancedLines, createdByUserId: USER });
    const data = prisma.journalEntry.create.mock.calls[0][0].data;
    expect(data.status).toBe('POSTED');
    expect(data.postedAt).toBeInstanceOf(Date);
  });

  it('rejects an unbalanced entry and writes nothing', async () => {
    await expect(
      service.postEntry({
        workspaceId: WORKSPACE,
        entryType: 'EXPENSE',
        lines: [
          { accountId: 'acc-cash', amount: '100.00' },
          { accountId: 'acc-income', amount: '-99.99' },
        ],
        createdByUserId: USER,
      }),
    ).rejects.toBeInstanceOf(BadRequestException);
    expect(prisma.journalEntry.create).not.toHaveBeenCalled();
  });

  it('rejects an entry with fewer than 2 lines', async () => {
    await expect(
      service.postEntry({
        workspaceId: WORKSPACE,
        entryType: 'EXPENSE',
        lines: [{ accountId: 'acc-cash', amount: '100.00' }],
        createdByUserId: USER,
      }),
    ).rejects.toBeInstanceOf(BadRequestException);
    expect(prisma.journalEntry.create).not.toHaveBeenCalled();
  });

  it('accepts decimal amounts that fail under floating point (0.1 + 0.2 - 0.3)', async () => {
    prisma.account.count.mockResolvedValue(3);
    await expect(
      service.postEntry({
        workspaceId: WORKSPACE,
        entryType: 'EXPENSE',
        lines: [
          { accountId: 'a', amount: '0.10' },
          { accountId: 'b', amount: '0.20' },
          { accountId: 'c', amount: '-0.30' },
        ],
        createdByUserId: USER,
      }),
    ).resolves.toBeDefined();
  });

  it('rejects an account that belongs to another workspace or is inactive', async () => {
    prisma.account.count.mockResolvedValue(1); // only 1 of the 2 accounts is owned and active
    await expect(
      service.postEntry({ workspaceId: WORKSPACE, entryType: 'EXPENSE', lines: balancedLines, createdByUserId: USER }),
    ).rejects.toThrow('One or more accounts are invalid or inactive');
    expect(prisma.journalEntry.create).not.toHaveBeenCalled();
  });

  it('rejects a contact that belongs to another workspace', async () => {
    prisma.contact.count.mockResolvedValue(0);
    await expect(
      service.postEntry({
        workspaceId: WORKSPACE,
        entryType: 'EXPENSE',
        lines: balancedLines,
        contactId: 'foreign-contact',
        createdByUserId: USER,
      }),
    ).rejects.toThrow('Invalid contact');
  });

  it('holds the entry as PENDING_APPROVAL when the debit total reaches the threshold', async () => {
    prisma.workspace.findUniqueOrThrow.mockResolvedValue({ id: WORKSPACE, approvalThreshold: '100.00' });
    await service.postEntry({ workspaceId: WORKSPACE, entryType: 'EXPENSE', lines: balancedLines, createdByUserId: USER });
    const data = prisma.journalEntry.create.mock.calls[0][0].data;
    expect(data.status).toBe('PENDING_APPROVAL');
    expect(data.postedAt).toBeNull();
  });

  it('posts directly when the debit total is below the threshold', async () => {
    prisma.workspace.findUniqueOrThrow.mockResolvedValue({ id: WORKSPACE, approvalThreshold: '100.01' });
    await service.postEntry({ workspaceId: WORKSPACE, entryType: 'EXPENSE', lines: balancedLines, createdByUserId: USER });
    expect(prisma.journalEntry.create.mock.calls[0][0].data.status).toBe('POSTED');
  });
});

describe('LedgerService.reverseEntry', () => {
  let prisma: PrismaMock;
  let service: LedgerService;

  const posted = {
    id: 'entry-1',
    workspaceId: WORKSPACE,
    status: 'POSTED',
    entryType: 'EXPENSE',
    memo: 'Feed',
    contactId: null,
    animalId: null,
    landParcelId: null,
    isHousehold: false,
    lines: [
      { accountId: 'acc-cash', amount: '100.0000' },
      { accountId: 'acc-income', amount: '-100.0000' },
    ],
  };

  beforeEach(() => {
    prisma = createPrismaMock();
    service = createService(prisma);
  });

  it('creates a mirrored entry that nets the original to zero', async () => {
    prisma.journalEntry.findUnique.mockResolvedValueOnce(posted).mockResolvedValueOnce(null);
    await service.reverseEntry('entry-1', WORKSPACE, USER);
    const data = prisma.journalEntry.create.mock.calls[0][0].data;
    expect(data.memo).toBe('Reversal of: Feed');
    expect(data.reversalOf).toEqual({ connect: { id: 'entry-1' } });
    expect(data.lines.create.map((l: { amount: string }) => l.amount)).toEqual(['-100.0000', '100.0000']);
  });

  it('rejects a second reversal of the same entry', async () => {
    prisma.journalEntry.findUnique.mockResolvedValueOnce(posted).mockResolvedValueOnce({ id: 'rev-1' });
    await expect(service.reverseEntry('entry-1', WORKSPACE, USER)).rejects.toThrow('already been reversed');
    expect(prisma.journalEntry.create).not.toHaveBeenCalled();
  });

  it('rejects reversing an entry that is not POSTED', async () => {
    prisma.journalEntry.findUnique.mockResolvedValueOnce({ ...posted, status: 'PENDING_APPROVAL' });
    await expect(service.reverseEntry('entry-1', WORKSPACE, USER)).rejects.toThrow('Only a posted entry');
  });

  it('returns not-found for an entry in another workspace', async () => {
    prisma.journalEntry.findUnique.mockResolvedValueOnce({ ...posted, workspaceId: 'other-ws' });
    await expect(service.reverseEntry('entry-1', WORKSPACE, USER)).rejects.toBeInstanceOf(NotFoundException);
  });
});
