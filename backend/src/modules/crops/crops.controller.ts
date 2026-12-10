import { Body, Controller, Delete, Get, Param, Patch, Post, Query, UseGuards } from '@nestjs/common';
import { AuditAction } from '../../common/decorators/audit-action.decorator.js';
import { Roles } from '../../common/decorators/roles.decorator.js';
import { RolesGuard } from '../../common/guards/roles.guard.js';
import { WorkspaceGuard } from '../../common/guards/workspace.guard.js';
import { RECORD_MANAGERS, RECORD_WRITERS } from '../../common/roles/record-roles.js';
import { CreateCropDto } from './dto/create-crop.dto.js';
import { UpdateCropDto } from './dto/update-crop.dto.js';
import { CropsService } from './crops.service.js';
import { Feature } from '../../common/decorators/feature.decorator.js';

/** Agriculture — crops (2026-11-07). */
@Feature('AGRICULTURE')
@Controller('workspaces/:workspaceId/crops')
@UseGuards(WorkspaceGuard)
export class CropsController {
  constructor(private readonly crops: CropsService) {}

  @Post()
  @UseGuards(RolesGuard)
  @Roles(...RECORD_WRITERS)
  @AuditAction('agriculture.crop.create')
  create(@Param('workspaceId') workspaceId: string, @Body() dto: CreateCropDto) {
    return this.crops.create(workspaceId, dto);
  }

  @Get()
  findAll(@Param('workspaceId') workspaceId: string, @Query('status') status?: string) {
    return this.crops.findAll(workspaceId, status);
  }

  @Get('summary')
  summary(@Param('workspaceId') workspaceId: string) {
    return this.crops.summary(workspaceId);
  }

  @Get(':cropId')
  findOne(@Param('workspaceId') workspaceId: string, @Param('cropId') cropId: string) {
    return this.crops.findOne(workspaceId, cropId);
  }

  @Patch(':cropId')
  @UseGuards(RolesGuard)
  @Roles(...RECORD_WRITERS)
  @AuditAction('agriculture.crop.update')
  update(@Param('workspaceId') workspaceId: string, @Param('cropId') cropId: string, @Body() dto: UpdateCropDto) {
    return this.crops.update(workspaceId, cropId, dto);
  }

  @Delete(':cropId')
  @UseGuards(RolesGuard)
  @Roles(...RECORD_MANAGERS)
  @AuditAction('agriculture.crop.delete')
  async remove(@Param('workspaceId') workspaceId: string, @Param('cropId') cropId: string) {
    await this.crops.remove(workspaceId, cropId);
  }
}
