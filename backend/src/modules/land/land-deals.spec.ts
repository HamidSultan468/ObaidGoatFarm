import { BadRequestException } from '@nestjs/common';
import { describe, expect, it, vi } from 'vitest';
import { Money } from '../../common/money/money.js';
import { assertBalanced } from '../accounting/ledger/balance.util.js';
import { LandDealsService } from './land-deals.service.js';
import { buyLines, leaseLines, sellLines, type DealAccounts } from './land-deals.util.js';

const A: DealAccounts = {
  payment: 'cash',
  land: 'land',
  payable: 'ap',
  receivable: 'ar',
  gain: 'gain',
  loss: 'loss',
  leaseIncome: 'lease-in',
  leaseExpense: 'lease-out',
};

const amounts = (lines: { accountId: string; amount: string }[]) => Object.fromEntries(lines.map((l) => [l.accountId, l.amount]));

describe('land deal ledger lines', () => {
  it('buy, paid in full: Dr Land, Cr cash', () => {
    const lines = buyLines('500000', undefined, A);
    expect(amounts(lines)).toEqual({ land: '500000.0000', cash: '-500000.0000' });
    expect(() => assertBalanced(lines)).not.toThrow();
  });

  it('buy, part paid: the rest goes to Accounts Payable', () => {
    const lines = buyLines('500000', '200000', A);
    expect(amounts(lines)).toEqual({ land: '500000.0000', cash: '-200000.0000', ap: '-300000.0000' });
    expect(() => assertBalanced(lines)).not.toThrow();
  });

  it('sell above cost: gain; below cost: loss; part received: receivable', () => {
    const gain = sellLines('650000', '400000', Money.from('500000'), A);
    expect(amounts(gain)).toEqual({ cash: '400000.0000', ar: '250000.0000', land: '-500000.0000', gain: '-150000.0000' });
    expect(() => assertBalanced(gain)).not.toThrow();
    const loss = sellLines('450000', undefined, Money.from('500000'), A);
    expect(amounts(loss)).toEqual({ cash: '450000.0000', land: '-500000.0000', loss: '50000.0000' });
    expect(() => assertBalanced(loss)).not.toThrow();
  });

  it('sell land with no booked cost: all of the price is gain', () => {
    expect(amounts(sellLines('100000', undefined, Money.zero(), A))).toEqual({ cash: '100000.0000', gain: '-100000.0000' });
  });

  it('lease out earns income; lease in is an expense', () => {
    const out = leaseLines('OUT', '60000', '20000', A);
    expect(amounts(out)).toEqual({ cash: '20000.0000', ar: '40000.0000', 'lease-in': '-60000.0000' });
    const inn = leaseLines('IN', '60000', undefined, A);
    expect(amounts(inn)).toEqual({ 'lease-out': '60000.0000', cash: '-60000.0000' });
    expect(() => assertBalanced(out)).not.toThrow();
    expect(() => assertBalanced(inn)).not.toThrow();
  });

  it('refuses a zero price and a payment above the price', () => {
    expect(() => buyLines('0', undefined, A)).toThrow(BadRequestException);
    expect(() => buyLines('100', '150', A)).toThrow(BadRequestException);
  });
});

function build() {
  const account = (id: string, extra: object = {}) => ({ id, isActive: true, isHousehold: false, kind: 'GENERAL', type: 'ASSET', ...extra });
  const prisma = {
    account: {
      findFirst: vi.fn().mockImplementation(({ where }) => {
        if (where.id === 'cash') return Promise.resolve(account('cash', { kind: 'CASH' }));
        if (where.kind === 'PAYABLE') return Promise.resolve(account('ap'));
        if (where.kind === 'RECEIVABLE') return Promise.resolve(account('ar'));
        return Promise.resolve(null);
      }),
      findUnique: vi.fn().mockResolvedValue(null),
      create: vi.fn().mockImplementation(({ data }) => Promise.resolve({ id: `acc-${data.code}` })),
    },
    contact: {
      findFirst: vi.fn().mockResolvedValue(null),
      create: vi.fn().mockResolvedValue({ id: 'c1' }),
    },
    landParcel: {
      create: vi.fn().mockImplementation(({ data }) => Promise.resolve({ id: 'p1', ...data })),
      findFirst: vi.fn().mockResolvedValue({ id: 'p1', status: 'ACTIVE', tenure: 'OWNED', name: 'North field', surveyNumber: 'K-112' }),
      findUniqueOrThrow: vi.fn().mockResolvedValue({ id: 'p1', name: 'North field', surveyNumber: 'K-112' }),
      update: vi.fn().mockResolvedValue({}),
      delete: vi.fn().mockResolvedValue({}),
    },
    journalLine: { findMany: vi.fn().mockResolvedValue([{ amount: '500000.0000' }]) },
  };
  const ledger = { postEntry: vi.fn().mockResolvedValue({ id: 'e1', status: 'POSTED' }) };
  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  return { service: new LandDealsService(prisma as any, ledger as any), prisma, ledger };
}

const deal = { dealDate: '2026-12-09', price: '500000', partyName: 'Ahmed', paymentAccountId: 'cash' };

describe('LandDealsService', () => {
  it('buy: creates the parcel (owned, khasra, area) and posts the entry tagged to it and the seller', async () => {
    const { service, prisma, ledger } = build();
    const result = await service.buy('w1', 'u1', { ...deal, paidNow: '200000', name: 'North field', surveyNumber: 'K-112', areaValue: '8', areaUnit: 'KANAL' });
    expect(prisma.landParcel.create.mock.calls[0][0].data).toMatchObject({ tenure: 'OWNED', status: 'ACTIVE', surveyNumber: 'K-112', counterpartyContactId: 'c1' });
    expect(prisma.contact.create).toHaveBeenCalledWith({ data: { workspaceId: 'w1', type: 'SUPPLIER', name: 'Ahmed' } });
    const post = ledger.postEntry.mock.calls[0][0];
    expect(post).toMatchObject({ workspaceId: 'w1', landParcelId: 'p1', contactId: 'c1', createdByUserId: 'u1' });
    expect(amounts(post.lines)).toEqual({ 'acc-1510': '500000.0000', cash: '-200000.0000', ap: '-300000.0000' });
    expect(post.memo).toContain('K-112');
    expect(result).toEqual({ parcelId: 'p1', entryId: 'e1', entryStatus: 'POSTED' });
  });

  it('buy: when the entry fails the new parcel is removed again', async () => {
    const { service, prisma, ledger } = build();
    ledger.postEntry.mockRejectedValueOnce(new BadRequestException('nope'));
    await expect(service.buy('w1', 'u1', { ...deal, name: 'N', surveyNumber: 'K', areaValue: '1', areaUnit: 'ACRE' })).rejects.toThrow('nope');
    expect(prisma.landParcel.delete).toHaveBeenCalledWith({ where: { id: 'p1' } });
  });

  it('only pays through an active cash or bank account', async () => {
    const { service } = build();
    await expect(service.buy('w1', 'u1', { ...deal, paymentAccountId: 'other', name: 'N', surveyNumber: 'K', areaValue: '1', areaUnit: 'ACRE' })).rejects.toBeInstanceOf(BadRequestException);
  });

  it('sell: books out the purchase cost, records the gain and marks the parcel sold', async () => {
    const { service, prisma, ledger } = build();
    await service.sell('w1', 'u1', { ...deal, price: '650000', parcelId: 'p1' });
    expect(amounts(ledger.postEntry.mock.calls[0][0].lines)).toEqual({ cash: '650000.0000', 'acc-1510': '-500000.0000', 'acc-4510': '-150000.0000' });
    expect(prisma.landParcel.update).toHaveBeenCalledWith({ where: { id: 'p1' }, data: { status: 'SOLD', counterpartyContactId: 'c1' } });
  });

  it('sell: sold or leased-in land cannot be sold', async () => {
    const { service, prisma } = build();
    prisma.landParcel.findFirst.mockResolvedValueOnce({ id: 'p1', status: 'SOLD', tenure: 'OWNED' });
    await expect(service.sell('w1', 'u1', { ...deal, parcelId: 'p1' })).rejects.toBeInstanceOf(BadRequestException);
  });

  it('lease out: updates the parcel lease after posting the rent income', async () => {
    const { service, prisma, ledger } = build();
    await service.lease('w1', 'u1', { ...deal, price: '60000', direction: 'OUT', parcelId: 'p1', leaseStartDate: '2026-12-01', leaseEndDate: '2027-11-30' });
    expect(amounts(ledger.postEntry.mock.calls[0][0].lines)).toEqual({ cash: '60000.0000', 'acc-4520': '-60000.0000' });
    expect(prisma.landParcel.update.mock.calls[0][0].data).toMatchObject({ tenure: 'LEASED_OUT', counterpartyContactId: 'c1' });
  });

  it('lease: needs a parcel to lease out, end after start, and khasra + area for new leased-in land', async () => {
    const { service } = build();
    const lease = { ...deal, leaseStartDate: '2026-12-01', leaseEndDate: '2027-11-30' };
    await expect(service.lease('w1', 'u1', { ...lease, direction: 'OUT' })).rejects.toBeInstanceOf(BadRequestException);
    await expect(service.lease('w1', 'u1', { ...lease, direction: 'IN' })).rejects.toBeInstanceOf(BadRequestException);
    await expect(service.lease('w1', 'u1', { ...lease, direction: 'IN', leaseEndDate: '2026-11-01', parcelId: 'p1' })).rejects.toBeInstanceOf(BadRequestException);
  });

  it('lease in new land: creates a leased-in parcel and posts the rent expense', async () => {
    const { service, prisma, ledger } = build();
    await service.lease('w1', 'u1', { ...deal, price: '60000', direction: 'IN', leaseStartDate: '2026-12-01', leaseEndDate: '2027-11-30', name: 'River plot', surveyNumber: 'K-9', areaValue: '4', areaUnit: 'KANAL' });
    expect(prisma.landParcel.create.mock.calls[0][0].data).toMatchObject({ tenure: 'LEASED_IN', surveyNumber: 'K-9' });
    expect(amounts(ledger.postEntry.mock.calls[0][0].lines)).toEqual({ 'acc-5520': '60000.0000', cash: '-60000.0000' });
  });
});
