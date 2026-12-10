import { Body, Controller, Delete, Get, HttpCode, HttpStatus, Param, Post, UseGuards } from '@nestjs/common';
import { AuditAction } from '../../common/decorators/audit-action.decorator.js';
import { CurrentUser, type AuthenticatedUser } from '../../common/decorators/current-user.decorator.js';
import { WorkspaceGuard } from '../../common/guards/workspace.guard.js';
import { CreateSavedReportDto } from './dto/create-saved-report.dto.js';
import { SavedReportsService } from './saved-reports.service.js';
import { Feature } from '../../common/decorators/feature.decorator.js';

/** Any member may save/open/delete their own workspace's saved reports — opening one just re-runs the real, already role-gated analytics endpoint, so there's nothing extra to protect here. */
@Feature('REPORTS')
@Controller('workspaces/:workspaceId/saved-reports')
@UseGuards(WorkspaceGuard)
export class SavedReportsController {
  constructor(private readonly savedReports: SavedReportsService) {}

  @Post()
  @AuditAction('savedReport.create')
  create(@Param('workspaceId') workspaceId: string, @CurrentUser() user: AuthenticatedUser, @Body() dto: CreateSavedReportDto) {
    return this.savedReports.create(workspaceId, user.userId, dto);
  }

  @Get()
  findAll(@Param('workspaceId') workspaceId: string) {
    return this.savedReports.findAll(workspaceId);
  }

  @Delete(':id')
  @HttpCode(HttpStatus.NO_CONTENT)
  @AuditAction('savedReport.delete')
  async delete(@Param('workspaceId') workspaceId: string, @Param('id') id: string): Promise<void> {
    await this.savedReports.delete(workspaceId, id);
  }
}
