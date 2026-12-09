import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service.js';
import { Money } from '../../common/money/money.js';
import { LedgerService } from '../accounting/ledger/ledger.service.js';
import type { CreateInvoiceDto } from './dto/create-invoice.dto.js';
import type { IssueInvoiceDto } from './dto/issue-invoice.dto.js';
import type { MarkInvoicePaidDto } from './dto/mark-invoice-paid.dto.js';

const withExactAmounts = <T extends { quantity: { toString(): string }; unitPrice: { toString(): string }; lineTotal: { toString(): string } }>(item: T) => ({
  ...item,
  quantity: Money.from(item.quantity.toString()).toFixed(4),
  unitPrice: Money.from(item.unitPrice.toString()).toFixed(4),
  lineTotal: Money.from(item.lineTotal.toString()).toFixed(4),
});

@Injectable()
export class InvoicesService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly ledger: LedgerService,
  ) {}

  private computeTotal(items: { quantity: string; unitPrice: string }[]): Money {
    return Money.sum(items.map((i) => Money.from(i.quantity).multiply(Money.from(i.unitPrice))));
  }

  private async requireReceivableAccount(workspaceId: string) {
    const account = await this.prisma.account.findFirst({ where: { workspaceId, kind: 'RECEIVABLE', isHousehold: false } });
    if (!account) throw new BadRequestException('No Accounts Receivable account found for this workspace');
    return account;
  }

  async create(workspaceId: string, userId: string, dto: CreateInvoiceDto) {
    const total = this.computeTotal(dto.items);
    const invoiceNumber = dto.invoiceNumber?.trim() || `INV-${Date.now().toString(36).toUpperCase()}`;

    const existing = await this.prisma.invoice.findUnique({ where: { workspaceId_invoiceNumber: { workspaceId, invoiceNumber } } });
    if (existing) throw new BadRequestException('An invoice with this number already exists');

    let journalEntryId: string | undefined;
    if (dto.issueNow) {
      if (!dto.incomeAccountId) throw new BadRequestException('incomeAccountId is required to issue an invoice');
      const receivable = await this.requireReceivableAccount(workspaceId);
      const entry = await this.ledger.postEntry({
        workspaceId,
        entryType: 'INVOICE',
        createdByUserId: userId,
        contactId: dto.contactId,
        documentNumber: invoiceNumber,
        issueReceipt: true,
        lines: [
          { accountId: receivable.id, amount: total.toFixed(4) },
          { accountId: dto.incomeAccountId, amount: total.negate().toFixed(4) },
        ],
      });
      journalEntryId = entry.id;
    }

    const invoice = await this.prisma.invoice.create({
      data: {
        workspaceId,
        contactId: dto.contactId,
        invoiceNumber,
        status: dto.issueNow ? 'ISSUED' : 'DRAFT',
        issueDate: new Date(dto.issueDate),
        dueDate: dto.dueDate ? new Date(dto.dueDate) : undefined,
        notes: dto.notes,
        journalEntryId,
        createdByUserId: userId,
        items: {
          create: dto.items.map((item) => ({
            description: item.description,
            quantity: item.quantity,
            unitPrice: item.unitPrice,
            lineTotal: Money.from(item.quantity).multiply(Money.from(item.unitPrice)).toFixed(4),
          })),
        },
      },
      include: { items: true, contact: { select: { id: true, name: true, address: true } } },
    });

    return { ...invoice, items: invoice.items.map(withExactAmounts), total: total.toFixed(4) };
  }

  async findAll(workspaceId: string, status?: string) {
    const invoices = await this.prisma.invoice.findMany({
      where: { workspaceId, status: status as 'DRAFT' | 'ISSUED' | 'PAID' | undefined },
      include: { items: true, contact: { select: { id: true, name: true } } },
      orderBy: { createdAt: 'desc' },
    });
    return invoices.map((invoice) => ({ ...invoice, items: invoice.items.map(withExactAmounts), total: this.computeTotal(invoice.items.map((i) => ({ quantity: i.quantity.toString(), unitPrice: i.unitPrice.toString() }))).toFixed(4) }));
  }

  async findOne(workspaceId: string, invoiceId: string) {
    const invoice = await this.prisma.invoice.findUnique({
      where: { id: invoiceId },
      include: { items: true, contact: { select: { id: true, name: true, address: true, email: true, phone: true } } },
    });
    if (!invoice || invoice.workspaceId !== workspaceId) throw new NotFoundException('Invoice not found');
    const total = this.computeTotal(invoice.items.map((i) => ({ quantity: i.quantity.toString(), unitPrice: i.unitPrice.toString() })));
    return { ...invoice, items: invoice.items.map(withExactAmounts), total: total.toFixed(4) };
  }

  async issue(workspaceId: string, invoiceId: string, userId: string, dto: IssueInvoiceDto) {
    const invoice = await this.findOne(workspaceId, invoiceId);
    if (invoice.status !== 'DRAFT') throw new BadRequestException('Only a draft invoice can be issued');

    const receivable = await this.requireReceivableAccount(workspaceId);
    const total = Money.from(invoice.total);
    const entry = await this.ledger.postEntry({
      workspaceId,
      entryType: 'INVOICE',
      createdByUserId: userId,
      contactId: invoice.contactId ?? undefined,
      documentNumber: invoice.invoiceNumber,
      issueReceipt: true,
      lines: [
        { accountId: receivable.id, amount: total.toFixed(4) },
        { accountId: dto.incomeAccountId, amount: total.negate().toFixed(4) },
      ],
    });

    return this.prisma.invoice.update({
      where: { id: invoiceId },
      data: { status: 'ISSUED', journalEntryId: entry.id },
      include: { items: true, contact: { select: { id: true, name: true } } },
    });
  }

  async markPaid(workspaceId: string, invoiceId: string, userId: string, dto: MarkInvoicePaidDto) {
    const invoice = await this.findOne(workspaceId, invoiceId);
    if (invoice.status !== 'ISSUED') throw new BadRequestException('Only an issued invoice can be marked paid');

    const receivable = await this.requireReceivableAccount(workspaceId);
    const total = Money.from(invoice.total);
    await this.ledger.postEntry({
      workspaceId,
      entryType: 'PAYMENT_RECEIVED',
      createdByUserId: userId,
      contactId: invoice.contactId ?? undefined,
      documentNumber: invoice.invoiceNumber,
      lines: [
        { accountId: dto.toAccountId, amount: total.toFixed(4) },
        { accountId: receivable.id, amount: total.negate().toFixed(4) },
      ],
    });

    return this.prisma.invoice.update({ where: { id: invoiceId }, data: { status: 'PAID' } });
  }

  async getWorkspaceName(workspaceId: string): Promise<string> {
    const workspace = await this.prisma.workspace.findUniqueOrThrow({ where: { id: workspaceId }, select: { name: true } });
    return workspace.name;
  }

  async delete(workspaceId: string, invoiceId: string) {
    const invoice = await this.findOne(workspaceId, invoiceId);
    if (invoice.status !== 'DRAFT') throw new BadRequestException('Only a draft invoice can be deleted — an issued one must stay for the audit trail');
    await this.prisma.invoice.delete({ where: { id: invoiceId } });
  }
}
