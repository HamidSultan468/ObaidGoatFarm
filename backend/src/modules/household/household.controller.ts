import { Body, Controller, Get, Param, Post, Query, UseGuards } from '@nestjs/common';
import { AuditAction } from '../../common/decorators/audit-action.decorator.js';
import { CurrentUser, type AuthenticatedUser } from '../../common/decorators/current-user.decorator.js';
import { Roles } from '../../common/decorators/roles.decorator.js';
import { RolesGuard } from '../../common/guards/roles.guard.js';
import { WorkspaceGuard } from '../../common/guards/workspace.guard.js';
import { RecordHouseholdExpenseDto } from './dto/record-household-expense.dto.js';
import { RecordHouseholdIncomeDto } from './dto/record-household-income.dto.js';
import { HouseholdService } from './household.service.js';

/**
 * Household Accounts — personal/family money, kept in its own book but
 * posted through the same double-entry ledger as the farm's business books
 * (ACCOUNTING.md; see Account.isHousehold / JournalEntry.isHousehold).
 * Restricted to OWNER/ADMIN: this is the household's private money, not
 * farm-operations data every STAFF member should see.
 */
@Controller('workspaces/:workspaceId/household')
@UseGuards(WorkspaceGuard, RolesGuard)
@Roles('OWNER', 'ADMIN')
export class HouseholdController {
  constructor(private readonly household: HouseholdService) {}

  @Get('accounts')
  listAccounts(@Param('workspaceId') workspaceId: string) {
    return this.household.listAccounts(workspaceId);
  }

  @Post('income')
  @AuditAction('household.income.record')
  recordIncome(
    @Param('workspaceId') workspaceId: string,
    @CurrentUser() user: AuthenticatedUser,
    @Body() dto: RecordHouseholdIncomeDto,
  ) {
    return this.household.recordIncome(workspaceId, user.userId, dto);
  }

  @Post('expense')
  @AuditAction('household.expense.record')
  recordExpense(
    @Param('workspaceId') workspaceId: string,
    @CurrentUser() user: AuthenticatedUser,
    @Body() dto: RecordHouseholdExpenseDto,
  ) {
    return this.household.recordExpense(workspaceId, user.userId, dto);
  }

  @Get()
  findAll(@Param('workspaceId') workspaceId: string, @Query('limit') limit?: string) {
    return this.household.findAll(workspaceId, limit ? Number.parseInt(limit, 10) : undefined);
  }

  @Get('summary')
  summary(@Param('workspaceId') workspaceId: string, @Query('days') days?: string) {
    const parsed = days ? Number.parseInt(days, 10) : 30;
    const clamped = Number.isFinite(parsed) ? Math.min(Math.max(parsed, 1), 365) : 30;
    return this.household.summary(workspaceId, clamped);
  }

  @Post(':entryId/reverse')
  @AuditAction('household.entry.reverse')
  reverse(@Param('workspaceId') workspaceId: string, @Param('entryId') entryId: string, @CurrentUser() user: AuthenticatedUser) {
    return this.household.reverse(workspaceId, entryId, user.userId);
  }
}
