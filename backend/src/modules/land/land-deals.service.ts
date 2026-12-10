import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import type { ContactType } from '@prisma/client';
import { Money } from '../../common/money/money.js';
import { PrismaService } from '../../prisma/prisma.service.js';
import { assertBalanced } from '../accounting/ledger/balance.util.js';
import { LedgerService, type PostLineInput } from '../accounting/ledger/ledger.service.js';
import { toSquareFeet } from './area.util.js';
import type { BuyLandDto, LeaseLandDto, SellLandDto } from './dto/land-deal.dto.js';
import { buyLines, LAND_DEAL_ACCOUNTS, leaseLines, sellLines, type DealAccounts } from './land-deals.util.js';

type Base = Pick<BuyLandDto, 'paymentAccountId' | 'contactId' | 'partyName'>;

/**
 * Land templates (DECISIONS.md D075): buying, selling and leasing land in
 * one step — the parcel record and its balanced ledger entry together, tagged
 * to the parcel and the other party, through the one ledger engine.
 */
@Injectable()
export class LandDealsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly ledger: LedgerService,
  ) {}

  /** The template accounts (created once per workspace) plus the chosen cash/bank account. */
  private async accounts(workspaceId: string, paymentAccountId: string): Promise<DealAccounts> {
    const payment = await this.prisma.account.findFirst({ where: { id: paymentAccountId, workspaceId } });
    if (!payment || !payment.isActive || payment.isHousehold || (payment.kind !== 'CASH' && payment.kind !== 'BANK')) {
      throw new BadRequestException('Choose an active cash or bank account');
    }
    const byKind = async (kind: 'PAYABLE' | 'RECEIVABLE') => {
      const account = await this.prisma.account.findFirst({ where: { workspaceId, kind, isHousehold: false, isActive: true }, orderBy: { code: 'asc' } });
      if (!account) throw new BadRequestException(`No ${kind === 'PAYABLE' ? 'Accounts Payable' : 'Accounts Receivable'} account`);
      return account.id;
    };
    const ensure = async (spec: (typeof LAND_DEAL_ACCOUNTS)[keyof typeof LAND_DEAL_ACCOUNTS]) => {
      const existing = await this.prisma.account.findUnique({ where: { workspaceId_code: { workspaceId, code: spec.code } } });
      if (existing) {
        if (existing.type !== spec.type) throw new BadRequestException(`Account code ${spec.code} is already used for another kind of account`);
        return existing.id;
      }
      const created = await this.prisma.account.create({ data: { workspaceId, ...spec, isSystemAccount: true } });
      return created.id;
    };
    return {
      payment: payment.id,
      payable: await byKind('PAYABLE'),
      receivable: await byKind('RECEIVABLE'),
      land: await ensure(LAND_DEAL_ACCOUNTS.land),
      gain: await ensure(LAND_DEAL_ACCOUNTS.gain),
      loss: await ensure(LAND_DEAL_ACCOUNTS.loss),
      leaseIncome: await ensure(LAND_DEAL_ACCOUNTS.leaseIncome),
      leaseExpense: await ensure(LAND_DEAL_ACCOUNTS.leaseExpense),
    };
  }

  /** The other party: the given contact, or one with the same name, or a new one. */
  private async party(workspaceId: string, dto: Base, type: ContactType) {
    if (dto.contactId) {
      const contact = await this.prisma.contact.findFirst({ where: { id: dto.contactId, workspaceId } });
      if (!contact) throw new BadRequestException('Invalid contact');
      return contact.id;
    }
    const name = dto.partyName.trim();
    const existing = await this.prisma.contact.findFirst({ where: { workspaceId, name: { equals: name, mode: 'insensitive' } } });
    if (existing) return existing.id;
    const created = await this.prisma.contact.create({ data: { workspaceId, type, name } });
    return created.id;
  }

  private memo(kind: string, name: string, surveyNumber: string | null | undefined, notes?: string) {
    const khasra = surveyNumber ? ` (${surveyNumber})` : '';
    return `${kind}: ${name}${khasra}${notes ? ` — ${notes}` : ''}`.slice(0, 500);
  }

  private async post(workspaceId: string, userId: string, lines: PostLineInput[], extra: { memo: string; contactId: string; landParcelId: string; documentNumber?: string }) {
    assertBalanced(lines);
    return this.ledger.postEntry({ workspaceId, entryType: 'MANUAL', createdByUserId: userId, lines, ...extra });
  }

  async buy(workspaceId: string, userId: string, dto: BuyLandDto) {
    const accounts = await this.accounts(workspaceId, dto.paymentAccountId);
    const lines = buyLines(dto.price, dto.paidNow, accounts);
    const contactId = await this.party(workspaceId, dto, 'SUPPLIER');
    const parcel = await this.prisma.landParcel.create({
      data: {
        workspaceId,
        name: dto.name.trim(),
        surveyNumber: dto.surveyNumber.trim(),
        location: dto.location,
        tenure: 'OWNED',
        status: 'ACTIVE',
        areaValue: dto.areaValue,
        areaUnit: dto.areaUnit,
        areaSqFt: toSquareFeet(dto.areaValue, dto.areaUnit),
        acquisitionDate: new Date(dto.dealDate),
        counterpartyContactId: contactId,
        notes: dto.notes,
      },
    });
    try {
      const entry = await this.post(workspaceId, userId, lines, {
        memo: this.memo('Land purchase', parcel.name, parcel.surveyNumber, dto.notes),
        contactId,
        landParcelId: parcel.id,
        documentNumber: dto.documentNumber,
      });
      return { parcelId: parcel.id, entryId: entry.id, entryStatus: entry.status };
    } catch (error) {
      // No half-done deal: without its ledger entry the new parcel is removed again.
      await this.prisma.landParcel.delete({ where: { id: parcel.id } });
      throw error;
    }
  }

  async sell(workspaceId: string, userId: string, dto: SellLandDto) {
    const parcel = await this.prisma.landParcel.findFirst({ where: { id: dto.parcelId, workspaceId } });
    if (!parcel) throw new NotFoundException('Land parcel not found');
    if (parcel.status !== 'ACTIVE' || parcel.tenure === 'LEASED_IN') throw new BadRequestException('Only active land you own can be sold');
    const accounts = await this.accounts(workspaceId, dto.paymentAccountId);
    // Cost = what was booked to the Land account for this parcel (its purchase).
    const costLines = await this.prisma.journalLine.findMany({
      where: { accountId: accounts.land, journalEntry: { landParcelId: parcel.id, status: 'POSTED', workspaceId } },
      select: { amount: true },
    });
    const costBasis = Money.sum(costLines.map((l) => Money.from(l.amount.toString())));
    const lines = sellLines(dto.price, dto.paidNow, costBasis.isNegative() ? Money.zero() : costBasis, accounts);
    const contactId = await this.party(workspaceId, dto, 'CUSTOMER');
    const entry = await this.post(workspaceId, userId, lines, {
      memo: this.memo('Land sale', parcel.name, parcel.surveyNumber, dto.notes),
      contactId,
      landParcelId: parcel.id,
      documentNumber: dto.documentNumber,
    });
    await this.prisma.landParcel.update({ where: { id: parcel.id }, data: { status: 'SOLD', counterpartyContactId: contactId } });
    return { parcelId: parcel.id, entryId: entry.id, entryStatus: entry.status, costBasis: costBasis.toFixed(2) };
  }

  async lease(workspaceId: string, userId: string, dto: LeaseLandDto) {
    if (new Date(dto.leaseEndDate) < new Date(dto.leaseStartDate)) throw new BadRequestException('leaseEndDate cannot be before leaseStartDate');
    const accounts = await this.accounts(workspaceId, dto.paymentAccountId);
    const lines = leaseLines(dto.direction, dto.price, dto.paidNow, accounts);
    const contactId = await this.party(workspaceId, dto, dto.direction === 'OUT' ? 'CUSTOMER' : 'SUPPLIER');
    const leaseData = {
      tenure: dto.direction === 'OUT' ? ('LEASED_OUT' as const) : ('LEASED_IN' as const),
      status: 'ACTIVE' as const,
      leaseStartDate: new Date(dto.leaseStartDate),
      leaseEndDate: new Date(dto.leaseEndDate),
      leaseTerms: dto.leaseTerms,
      counterpartyContactId: contactId,
    };

    let parcelId = dto.parcelId;
    let created = false;
    if (parcelId) {
      const parcel = await this.prisma.landParcel.findFirst({ where: { id: parcelId, workspaceId } });
      if (!parcel) throw new NotFoundException('Land parcel not found');
      if (parcel.status === 'SOLD') throw new BadRequestException('Sold land cannot be leased');
      if (dto.direction === 'OUT' && parcel.tenure === 'LEASED_IN') throw new BadRequestException('Land you lease in cannot be leased out here');
    } else {
      if (dto.direction === 'OUT') throw new BadRequestException('Choose which of your parcels is leased out');
      if (!dto.name || !dto.surveyNumber || !dto.areaValue || !dto.areaUnit) throw new BadRequestException('Name, khasra and area of the leased land are needed');
      const parcel = await this.prisma.landParcel.create({
        data: {
          workspaceId,
          name: dto.name.trim(),
          surveyNumber: dto.surveyNumber.trim(),
          location: dto.location,
          areaValue: dto.areaValue,
          areaUnit: dto.areaUnit,
          areaSqFt: toSquareFeet(dto.areaValue, dto.areaUnit),
          acquisitionDate: new Date(dto.dealDate),
          notes: dto.notes,
          ...leaseData,
        },
      });
      parcelId = parcel.id;
      created = true;
    }

    const parcel = await this.prisma.landParcel.findUniqueOrThrow({ where: { id: parcelId } });
    try {
      const entry = await this.post(workspaceId, userId, lines, {
        memo: this.memo(dto.direction === 'OUT' ? 'Land leased out' : 'Land leased in', parcel.name, parcel.surveyNumber, dto.notes),
        contactId,
        landParcelId: parcel.id,
        documentNumber: dto.documentNumber,
      });
      if (!created) await this.prisma.landParcel.update({ where: { id: parcel.id }, data: leaseData });
      return { parcelId: parcel.id, entryId: entry.id, entryStatus: entry.status };
    } catch (error) {
      if (created) await this.prisma.landParcel.delete({ where: { id: parcel.id } });
      throw error;
    }
  }
}
