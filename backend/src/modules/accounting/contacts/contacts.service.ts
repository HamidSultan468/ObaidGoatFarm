import { ConflictException, Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../../../prisma/prisma.service.js';
import { Money } from '../../../common/money/money.js';
import { NotificationsService } from '../../notifications/notifications.service.js';
import type { CreateContactDto } from './dto/create-contact.dto.js';
import type { CreateDeliveryDto } from './dto/create-delivery.dto.js';
import type { UpdateContactDto } from './dto/update-contact.dto.js';
import type { UpdateDeliveryDto } from './dto/update-delivery.dto.js';
import { NOTIFICATION_TEMPLATES } from '../../notifications/notification-templates.js';

const humanize = (v: string) => v.charAt(0) + v.slice(1).toLowerCase();

@Injectable()
export class ContactsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly notifications: NotificationsService,
  ) {}

  async create(workspaceId: string, dto: CreateContactDto) {
    const contact = await this.prisma.contact.create({
      data: {
        workspaceId,
        type: dto.type,
        name: dto.name,
        email: dto.email,
        phone: dto.phone,
        address: dto.address,
        notes: dto.notes,
      },
    });
    const kind = dto.type === 'SUPPLIER' ? 'supplier' : 'customer';
    await this.notifications.notifyByRule(workspaceId, {
      workspaceId,
      category: 'CONTACT_ACTIVITY',
      title: `New ${kind} added: ${contact.name}`,
      body: `${humanize(kind)} "${contact.name}" was added to the directory.`,
      template: { key: NOTIFICATION_TEMPLATES.contactAdded, params: { kind, name: contact.name } },
      link: `/contacts/${contact.id}`,
    });
    return contact;
  }

  async findAll(workspaceId: string) {
    return this.prisma.contact.findMany({ where: { workspaceId }, orderBy: { name: 'asc' } });
  }

  async findOne(workspaceId: string, contactId: string) {
    const contact = await this.prisma.contact.findUnique({ where: { id: contactId } });
    if (!contact || contact.workspaceId !== workspaceId) {
      throw new NotFoundException('Contact not found');
    }
    return contact;
  }

  async update(workspaceId: string, contactId: string, dto: UpdateContactDto) {
    await this.findOne(workspaceId, contactId);
    return this.prisma.contact.update({ where: { id: contactId }, data: dto });
  }

  async setActive(workspaceId: string, contactId: string, isActive: boolean) {
    await this.findOne(workspaceId, contactId);
    return this.prisma.contact.update({ where: { id: contactId }, data: { isActive } });
  }

  /** Deletes a contact with no ledger or invoice history (its deliveries go with it). */
  async remove(workspaceId: string, contactId: string) {
    await this.findOne(workspaceId, contactId);
    const [entries, invoices] = await Promise.all([
      this.prisma.journalEntry.count({ where: { contactId } }),
      this.prisma.invoice.count({ where: { contactId } }),
    ]);
    if (entries > 0 || invoices > 0) {
      throw new ConflictException('This contact has transactions or invoices, so it cannot be deleted. Mark it inactive instead.');
    }
    await this.prisma.contact.delete({ where: { id: contactId } });
  }

  /** A contact's "ledger": every posted journal entry tagged with them, newest first, plus a running total. */
  async getLedger(workspaceId: string, contactId: string) {
    await this.findOne(workspaceId, contactId);

    const entries = await this.prisma.journalEntry.findMany({
      where: { workspaceId, contactId, status: 'POSTED' },
      include: { lines: { include: { account: true } } },
      orderBy: { postedAt: 'asc' },
    });

    const total = Money.sum(
      entries.flatMap((entry) => entry.lines.map((line) => Money.from(line.amount.toString()))),
    );

    return { entries, totalNet: total.toFixed(4) };
  }

  // --- Delivery tracking -------------------------------------------------

  async listDeliveries(workspaceId: string, contactId: string) {
    await this.findOne(workspaceId, contactId);
    return this.prisma.contactDelivery.findMany({ where: { workspaceId, contactId }, orderBy: { expectedDeliveryDate: 'asc' } });
  }

  async createDelivery(workspaceId: string, contactId: string, dto: CreateDeliveryDto) {
    await this.findOne(workspaceId, contactId);
    return this.prisma.contactDelivery.create({
      data: {
        workspaceId,
        contactId,
        orderDate: new Date(dto.orderDate),
        expectedDeliveryDate: new Date(dto.expectedDeliveryDate),
      },
    });
  }

  async updateDelivery(workspaceId: string, deliveryId: string, dto: UpdateDeliveryDto) {
    const delivery = await this.requireDelivery(workspaceId, deliveryId);
    return this.prisma.contactDelivery.update({
      where: { id: delivery.id },
      data: {
        orderDate: dto.orderDate ? new Date(dto.orderDate) : undefined,
        expectedDeliveryDate: dto.expectedDeliveryDate ? new Date(dto.expectedDeliveryDate) : undefined,
        status: dto.status,
        deliveredAt: dto.status === 'DELIVERED' ? new Date() : dto.status === 'PENDING' ? null : undefined,
      },
    });
  }

  private async requireDelivery(workspaceId: string, deliveryId: string) {
    const delivery = await this.prisma.contactDelivery.findFirst({ where: { id: deliveryId, workspaceId } });
    if (!delivery) throw new NotFoundException('Delivery not found');
    return delivery;
  }
}
