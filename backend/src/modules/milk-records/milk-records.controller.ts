import { Body, Controller, Delete, Get, Param, Patch, Post, Query, UseGuards } from '@nestjs/common';
import { AuditAction } from '../../common/decorators/audit-action.decorator.js';
import { Roles } from '../../common/decorators/roles.decorator.js';
import { RolesGuard } from '../../common/guards/roles.guard.js';
import { WorkspaceGuard } from '../../common/guards/workspace.guard.js';
import { RECORD_MANAGERS, RECORD_WRITERS } from '../../common/roles/record-roles.js';
import { CreateMilkRecordDto } from './dto/create-milk-record.dto.js';
import { ListMilkRecordsQueryDto } from './dto/list-milk-records-query.dto.js';
import { UpdateMilkRecordDto } from './dto/update-milk-record.dto.js';
import { MilkRecordsService } from './milk-records.service.js';
import { Feature } from '../../common/decorators/feature.decorator.js';

/** Dairy — milk records (2026-11-07). */
@Feature('GOAT_FARM')
@Controller('workspaces/:workspaceId/milk-records')
@UseGuards(WorkspaceGuard)
export class MilkRecordsController {
  constructor(private readonly milkRecords: MilkRecordsService) {}

  @Post()
  @UseGuards(RolesGuard)
  @Roles(...RECORD_WRITERS)
  @AuditAction('dairy.milkRecord.create')
  create(@Param('workspaceId') workspaceId: string, @Body() dto: CreateMilkRecordDto) {
    return this.milkRecords.create(workspaceId, dto);
  }

  @Get()
  findAll(@Param('workspaceId') workspaceId: string, @Query() query: ListMilkRecordsQueryDto) {
    return this.milkRecords.findAll(workspaceId, query);
  }

  /** Dashboard's "Milk Record" card — total/average over `?days=` (default 30). */
  @Get('summary')
  summary(@Param('workspaceId') workspaceId: string, @Query('days') days?: string) {
    const window = Math.min(Math.max(Number.parseInt(days ?? '30', 10) || 30, 1), 365);
    const to = new Date();
    const from = new Date(to.getTime() - window * 24 * 60 * 60 * 1000);
    return this.milkRecords.summary(workspaceId, from, to);
  }

  @Patch(':recordId')
  @UseGuards(RolesGuard)
  @Roles(...RECORD_WRITERS)
  @AuditAction('dairy.milkRecord.update')
  update(@Param('workspaceId') workspaceId: string, @Param('recordId') recordId: string, @Body() dto: UpdateMilkRecordDto) {
    return this.milkRecords.update(workspaceId, recordId, dto);
  }

  @Delete(':recordId')
  @UseGuards(RolesGuard)
  @Roles(...RECORD_MANAGERS)
  @AuditAction('dairy.milkRecord.delete')
  async remove(@Param('workspaceId') workspaceId: string, @Param('recordId') recordId: string) {
    await this.milkRecords.remove(workspaceId, recordId);
  }
}
