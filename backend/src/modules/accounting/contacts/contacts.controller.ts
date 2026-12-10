import { Body, Controller, Delete, Get, Param, Patch, Post, UseGuards } from '@nestjs/common';
import { AuditAction } from '../../../common/decorators/audit-action.decorator.js';
import { Roles } from '../../../common/decorators/roles.decorator.js';
import { RolesGuard } from '../../../common/guards/roles.guard.js';
import { WorkspaceGuard } from '../../../common/guards/workspace.guard.js';
import { RECORD_MANAGERS } from '../../../common/roles/record-roles.js';
import { UpdateAccountStatusDto } from '../accounts/dto/update-account-status.dto.js';
import { ContactsService } from './contacts.service.js';
import { CreateContactDto } from './dto/create-contact.dto.js';
import { CreateDeliveryDto } from './dto/create-delivery.dto.js';
import { UpdateContactDto } from './dto/update-contact.dto.js';
import { UpdateDeliveryDto } from './dto/update-delivery.dto.js';
import { Feature } from '../../../common/decorators/feature.decorator.js';

@Feature('ACCOUNTS')
@Controller('workspaces/:workspaceId/contacts')
@UseGuards(WorkspaceGuard)
export class ContactsController {
  constructor(private readonly contactsService: ContactsService) {}

  @Post()
  @AuditAction('accounting.contact.create')
  async create(@Param('workspaceId') workspaceId: string, @Body() dto: CreateContactDto) {
    return this.contactsService.create(workspaceId, dto);
  }

  @Get()
  async findAll(@Param('workspaceId') workspaceId: string) {
    return this.contactsService.findAll(workspaceId);
  }

  @Get(':contactId')
  async findOne(@Param('workspaceId') workspaceId: string, @Param('contactId') contactId: string) {
    return this.contactsService.findOne(workspaceId, contactId);
  }

  @Get(':contactId/ledger')
  async getLedger(@Param('workspaceId') workspaceId: string, @Param('contactId') contactId: string) {
    return this.contactsService.getLedger(workspaceId, contactId);
  }

  @Patch(':contactId')
  @AuditAction('accounting.contact.update')
  async update(
    @Param('workspaceId') workspaceId: string,
    @Param('contactId') contactId: string,
    @Body() dto: UpdateContactDto,
  ) {
    return this.contactsService.update(workspaceId, contactId, dto);
  }

  @Patch(':contactId/status')
  @AuditAction('accounting.contact.setStatus')
  async setActive(
    @Param('workspaceId') workspaceId: string,
    @Param('contactId') contactId: string,
    @Body() dto: UpdateAccountStatusDto,
  ) {
    return this.contactsService.setActive(workspaceId, contactId, dto.isActive);
  }

  /**
   * Removes a contact that has no money history. A contact tagged on a posted
   * journal entry or an invoice cannot be deleted (posted entries are
   * immutable) — it is deactivated instead via PATCH :contactId/status.
   */
  @Delete(':contactId')
  @UseGuards(RolesGuard)
  @Roles(...RECORD_MANAGERS)
  @AuditAction('accounting.contact.delete')
  async remove(@Param('workspaceId') workspaceId: string, @Param('contactId') contactId: string) {
    await this.contactsService.remove(workspaceId, contactId);
  }

  // --- Delivery tracking -------------------------------------------------

  @Get(':contactId/deliveries')
  async listDeliveries(@Param('workspaceId') workspaceId: string, @Param('contactId') contactId: string) {
    return this.contactsService.listDeliveries(workspaceId, contactId);
  }

  @Post(':contactId/deliveries')
  @AuditAction('accounting.contact.delivery.create')
  async createDelivery(
    @Param('workspaceId') workspaceId: string,
    @Param('contactId') contactId: string,
    @Body() dto: CreateDeliveryDto,
  ) {
    return this.contactsService.createDelivery(workspaceId, contactId, dto);
  }

  @Patch(':contactId/deliveries/:deliveryId')
  @AuditAction('accounting.contact.delivery.update')
  async updateDelivery(
    @Param('workspaceId') workspaceId: string,
    @Param('deliveryId') deliveryId: string,
    @Body() dto: UpdateDeliveryDto,
  ) {
    return this.contactsService.updateDelivery(workspaceId, deliveryId, dto);
  }
}
