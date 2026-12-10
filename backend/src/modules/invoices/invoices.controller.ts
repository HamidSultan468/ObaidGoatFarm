import { Body, Controller, Delete, Get, HttpCode, HttpStatus, Param, Post, Query, Res, UseGuards } from '@nestjs/common';
import type { Response } from 'express';
import { AuditAction } from '../../common/decorators/audit-action.decorator.js';
import { CurrentUser, type AuthenticatedUser } from '../../common/decorators/current-user.decorator.js';
import { Roles } from '../../common/decorators/roles.decorator.js';
import { RolesGuard } from '../../common/guards/roles.guard.js';
import { WorkspaceGuard } from '../../common/guards/workspace.guard.js';
import { RECORD_MANAGERS, RECORD_WRITERS } from '../../common/roles/record-roles.js';
import { CreateInvoiceDto } from './dto/create-invoice.dto.js';
import { IssueInvoiceDto } from './dto/issue-invoice.dto.js';
import { MarkInvoicePaidDto } from './dto/mark-invoice-paid.dto.js';
import { parseLang } from '../../common/i18n/export-i18n.js';
import { renderInvoicePdf } from './invoice-pdf.js';
import { InvoicesService } from './invoices.service.js';
import { Feature } from '../../common/decorators/feature.decorator.js';

@Feature('ACCOUNTS')
@Controller('workspaces/:workspaceId/invoices')
@UseGuards(WorkspaceGuard)
export class InvoicesController {
  constructor(private readonly invoices: InvoicesService) {}

  @Post()
  @UseGuards(RolesGuard)
  @Roles(...RECORD_WRITERS)
  @AuditAction('invoice.create')
  create(@Param('workspaceId') workspaceId: string, @CurrentUser() user: AuthenticatedUser, @Body() dto: CreateInvoiceDto) {
    return this.invoices.create(workspaceId, user.userId, dto);
  }

  @Get()
  findAll(@Param('workspaceId') workspaceId: string, @Query('status') status?: string) {
    return this.invoices.findAll(workspaceId, status);
  }

  @Get(':invoiceId')
  findOne(@Param('workspaceId') workspaceId: string, @Param('invoiceId') invoiceId: string) {
    return this.invoices.findOne(workspaceId, invoiceId);
  }

  @Get(':invoiceId/pdf')
  async pdf(@Param('workspaceId') workspaceId: string, @Param('invoiceId') invoiceId: string, @Query('lang') lang: string | undefined, @Res() res: Response) {
    const invoice = await this.invoices.findOne(workspaceId, invoiceId);
    const workspace = await this.invoices.getWorkspaceName(workspaceId);
    const file = await renderInvoicePdf({
      workspaceName: workspace,
      invoiceNumber: invoice.invoiceNumber,
      status: invoice.status,
      issueDate: invoice.issueDate,
      dueDate: invoice.dueDate,
      contactName: invoice.contact?.name ?? null,
      contactAddress: invoice.contact?.address ?? null,
      notes: invoice.notes,
      items: invoice.items,
      total: invoice.total,
      lang: parseLang(lang),
    });
    res.set({
      'Content-Type': 'application/pdf',
      'Content-Length': String(file.length),
      'Content-Disposition': `attachment; filename="${invoice.invoiceNumber}.pdf"`,
      'Cache-Control': 'private, no-store',
      'X-Content-Type-Options': 'nosniff',
    });
    res.end(file);
  }

  @Post(':invoiceId/issue')
  @UseGuards(RolesGuard)
  @Roles(...RECORD_WRITERS)
  @AuditAction('invoice.issue')
  issue(
    @Param('workspaceId') workspaceId: string,
    @Param('invoiceId') invoiceId: string,
    @CurrentUser() user: AuthenticatedUser,
    @Body() dto: IssueInvoiceDto,
  ) {
    return this.invoices.issue(workspaceId, invoiceId, user.userId, dto);
  }

  @Post(':invoiceId/mark-paid')
  @UseGuards(RolesGuard)
  @Roles(...RECORD_WRITERS)
  @AuditAction('invoice.markPaid')
  markPaid(
    @Param('workspaceId') workspaceId: string,
    @Param('invoiceId') invoiceId: string,
    @CurrentUser() user: AuthenticatedUser,
    @Body() dto: MarkInvoicePaidDto,
  ) {
    return this.invoices.markPaid(workspaceId, invoiceId, user.userId, dto);
  }

  @Delete(':invoiceId')
  @HttpCode(HttpStatus.NO_CONTENT)
  @UseGuards(RolesGuard)
  @Roles(...RECORD_MANAGERS)
  @AuditAction('invoice.delete')
  async delete(@Param('workspaceId') workspaceId: string, @Param('invoiceId') invoiceId: string): Promise<void> {
    await this.invoices.delete(workspaceId, invoiceId);
  }
}
