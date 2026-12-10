import { Body, Controller, Delete, Get, HttpCode, HttpStatus, Param, Patch, Post, Query, Req, Res, UseGuards } from '@nestjs/common';
import type { Request, Response } from 'express';
import { AuditAction } from '../../common/decorators/audit-action.decorator.js';
import { CurrentUser, type AuthenticatedUser } from '../../common/decorators/current-user.decorator.js';
import type { WorkspaceMembershipContext } from '../../common/guards/workspace.guard.js';
import { WorkspaceGuard } from '../../common/guards/workspace.guard.js';
import { CreateExportTemplateDto, CreateReportScheduleDto, UpdateReportScheduleDto } from './dto/report-automation.dto.js';
import { ReportAutomationService } from './report-automation.service.js';
import { Feature } from '../../common/decorators/feature.decorator.js';

type MemberRequest = Request & { membership?: WorkspaceMembershipContext };

function sendFile(res: Response, file: { fileName: string; mimeType: string; bytes: Buffer }) {
  res.set({
    'Content-Type': file.mimeType,
    'Content-Length': String(file.bytes.length),
    'Content-Disposition': `attachment; filename="${file.fileName}"`,
    'Cache-Control': 'private, no-store',
    'X-Content-Type-Options': 'nosniff',
  });
  res.end(file.bytes);
}

/**
 * Scheduled reports and their files (D077) and export templates (D078). A
 * member only ever sees and uses reports their role may open (checked here
 * on every request, and again when a schedule runs).
 */
@Feature('REPORTS')
@Controller('workspaces/:workspaceId')
@UseGuards(WorkspaceGuard)
export class ReportAutomationController {
  constructor(private readonly automation: ReportAutomationService) {}

  @Get('report-schedules')
  listSchedules(@Param('workspaceId') workspaceId: string, @Req() req: MemberRequest) {
    return this.automation.listSchedules(workspaceId, req.membership!.role);
  }

  @Post('report-schedules')
  @AuditAction('report.schedule.create')
  createSchedule(@Param('workspaceId') workspaceId: string, @CurrentUser() user: AuthenticatedUser, @Req() req: MemberRequest, @Body() dto: CreateReportScheduleDto) {
    return this.automation.createSchedule(workspaceId, user.userId, req.membership!.role, dto);
  }

  @Patch('report-schedules/:id')
  @AuditAction('report.schedule.update')
  updateSchedule(@Param('workspaceId') workspaceId: string, @Param('id') id: string, @Req() req: MemberRequest, @Body() dto: UpdateReportScheduleDto) {
    return this.automation.updateSchedule(workspaceId, id, req.membership!.role, dto);
  }

  @Post('report-schedules/:id/run')
  @AuditAction('report.schedule.run')
  runSchedule(@Param('workspaceId') workspaceId: string, @Param('id') id: string, @Req() req: MemberRequest) {
    return this.automation.runScheduleNow(workspaceId, id, req.membership!.role);
  }

  @Delete('report-schedules/:id')
  @HttpCode(HttpStatus.NO_CONTENT)
  @AuditAction('report.schedule.delete')
  async deleteSchedule(@Param('workspaceId') workspaceId: string, @Param('id') id: string, @Req() req: MemberRequest) {
    await this.automation.deleteSchedule(workspaceId, id, req.membership!.role);
  }

  @Get('generated-reports')
  listFiles(@Param('workspaceId') workspaceId: string, @Req() req: MemberRequest) {
    return this.automation.listFiles(workspaceId, req.membership!.role);
  }

  @Get('generated-reports/:id/download')
  @AuditAction('report.file.download')
  async download(@Param('workspaceId') workspaceId: string, @Param('id') id: string, @Req() req: MemberRequest, @Res() res: Response) {
    sendFile(res, await this.automation.readFile(workspaceId, id, req.membership!.role));
  }

  @Delete('generated-reports/:id')
  @HttpCode(HttpStatus.NO_CONTENT)
  @AuditAction('report.file.delete')
  async deleteFile(@Param('workspaceId') workspaceId: string, @Param('id') id: string, @Req() req: MemberRequest) {
    await this.automation.deleteFile(workspaceId, id, req.membership!.role);
  }

  @Get('export-templates')
  listTemplates(@Param('workspaceId') workspaceId: string, @Req() req: MemberRequest) {
    return this.automation.listTemplates(workspaceId, req.membership!.role);
  }

  @Post('export-templates')
  @AuditAction('report.template.create')
  createTemplate(@Param('workspaceId') workspaceId: string, @CurrentUser() user: AuthenticatedUser, @Req() req: MemberRequest, @Body() dto: CreateExportTemplateDto) {
    return this.automation.createTemplate(workspaceId, user.userId, req.membership!.role, dto);
  }

  @Delete('export-templates/:id')
  @HttpCode(HttpStatus.NO_CONTENT)
  @AuditAction('report.template.delete')
  async deleteTemplate(@Param('workspaceId') workspaceId: string, @Param('id') id: string, @Req() req: MemberRequest) {
    await this.automation.deleteTemplate(workspaceId, id, req.membership!.role);
  }

  /** One tap: exports the template's report, columns, range and format. */
  @Get('export-templates/:id/export')
  @AuditAction('report.export')
  async exportTemplate(@Param('workspaceId') workspaceId: string, @Param('id') id: string, @Req() req: MemberRequest, @Query('lang') lang: string | undefined, @Res() res: Response) {
    sendFile(res, await this.automation.exportTemplate(workspaceId, id, req.membership!.role, lang));
  }
}
