import { BadRequestException } from '@nestjs/common';
import { describe, expect, it, vi } from 'vitest';
import { AccountsService } from './accounts.service.js';

const bank = { id: 'a1', workspaceId: 'w1', kind: 'BANK', code: '1010', name: 'Bank Account' };

const build = (account: object | null = bank) => {
  const prisma = {
    account: {
      findUnique: vi.fn().mockResolvedValue(account),
      create: vi.fn().mockImplementation(({ data }) => Promise.resolve({ id: 'new', ...data })),
      update: vi.fn().mockImplementation(({ data }) => Promise.resolve({ ...bank, ...data })),
    },
  };
  return { service: new AccountsService(prisma as never), prisma };
};

describe('bank account last 4 digits', () => {
  it('saves the last 4 digits on a bank account and clears them', async () => {
    const { service, prisma } = build();
    await service.setLastFour('w1', 'a1', '1234');
    expect(prisma.account.update.mock.calls[0][0].data).toEqual({ lastFour: '1234' });
    await service.setLastFour('w1', 'a1', null);
    expect(prisma.account.update.mock.calls[1][0].data).toEqual({ lastFour: null });
  });

  it('refuses digits on an account that is not a bank account', async () => {
    const { service } = build({ ...bank, kind: 'CASH' });
    await expect(service.setLastFour('w1', 'a1', '1234')).rejects.toBeInstanceOf(BadRequestException);
  });

  it('a new bank account can carry its last 4 digits; another kind cannot', async () => {
    const { service, prisma } = build(null);
    await service.create('w1', { code: '1020', name: 'HBL', type: 'ASSET', kind: 'BANK', lastFour: '8976' });
    expect(prisma.account.create.mock.calls[0][0].data.lastFour).toBe('8976');
    await expect(service.create('w1', { code: '1030', name: 'Cash box', type: 'ASSET', kind: 'CASH', lastFour: '8976' })).rejects.toBeInstanceOf(BadRequestException);
  });
});
