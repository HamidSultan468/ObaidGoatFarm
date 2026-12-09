import { ConflictException, NotFoundException } from '@nestjs/common';
import { describe, expect, it, vi } from 'vitest';
import { ContactsService } from './contacts.service.js';

function build(counts: { entries: number; invoices: number }, found = true) {
  const prisma = {
    contact: {
      findUnique: vi.fn().mockResolvedValue(found ? { id: 'c1', workspaceId: 'w1' } : null),
      delete: vi.fn().mockResolvedValue({}),
    },
    journalEntry: { count: vi.fn().mockResolvedValue(counts.entries) },
    invoice: { count: vi.fn().mockResolvedValue(counts.invoices) },
  };
  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  return { service: new ContactsService(prisma as any, {} as any), prisma };
}

describe('ContactsService.remove', () => {
  it('deletes a contact that has no money history', async () => {
    const { service, prisma } = build({ entries: 0, invoices: 0 });
    await service.remove('w1', 'c1');
    expect(prisma.contact.delete).toHaveBeenCalledWith({ where: { id: 'c1' } });
  });

  it('refuses when the contact is tagged on a posted journal entry (entries are immutable)', async () => {
    const { service, prisma } = build({ entries: 2, invoices: 0 });
    await expect(service.remove('w1', 'c1')).rejects.toBeInstanceOf(ConflictException);
    expect(prisma.contact.delete).not.toHaveBeenCalled();
  });

  it('refuses when the contact has an invoice', async () => {
    const { service } = build({ entries: 0, invoices: 1 });
    await expect(service.remove('w1', 'c1')).rejects.toBeInstanceOf(ConflictException);
  });

  it('is a 404 for a contact of another workspace / unknown id', async () => {
    const { service } = build({ entries: 0, invoices: 0 }, false);
    await expect(service.remove('w1', 'nope')).rejects.toBeInstanceOf(NotFoundException);
  });
});
