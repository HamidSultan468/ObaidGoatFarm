import { BadRequestException, Controller, Get, Param, Query, Req, Res, UseGuards } from '@nestjs/common';
import type { Request, Response } from 'express';
import { AuditAction } from '../../common/decorators/audit-action.decorator.js';
import type { WorkspaceMembershipContext } from '../../common/guards/workspace.guard.js';
import { WorkspaceGuard } from '../../common/guards/workspace.guard.js';
import { AnalyticsService } from './analytics.service.js';
import { parseLang } from '../../common/i18n/export-i18n.js';
import { localizeDocument } from './report-localize.js';
import { toCsv } from './exporters/csv.exporter.js';
import { toPdf } from './exporters/pdf.exporter.js';
import { toXlsx } from './exporters/xlsx.exporter.js';
import { canOpenReport, MIME_TYPES, REPORT_ACCESS, selectColumns } from './report-automation.util.js';
import type { ReportDocument } from './report-table.js';
import { Feature } from '../../common/decorators/feature.decorator.js';

const FORMATS = {
  csv: { contentType: MIME_TYPES.csv, render: (d: ReportDocument) => Promise.resolve(toCsv(d)) },
  xlsx: { contentType: MIME_TYPES.xlsx, render: (d: ReportDocument) => Promise.resolve(toXlsx(d)) },
  pdf: { contentType: MIME_TYPES.pdf, render: toPdf },
} as const;

type ReportRequest = Request & { membership?: WorkspaceMembershipContext };

@Feature('REPORTS')
@Controller('workspaces/:workspaceId/analytics')
@UseGuards(WorkspaceGuard)
export class AnalyticsController {
  constructor(private readonly analytics: AnalyticsService) {}

  /** Report names this member may open (drives the app's report menu). */
  @Get()
  available(@Req() req: ReportRequest) {
    const role = req.membership!.role;
    return Object.keys(REPORT_ACCESS).filter((name) => canOpenReport(name, role));
  }

  @Get(':report')
  async report(
    @Param('workspaceId') workspaceId: string,
    @Param('report') report: string,
    @Req() req: ReportRequest,
    @Query() query: Record<string, string | undefined>,
  ) {
    return this.analytics.buildReport(workspaceId, report, req.membership!.role, query);
  }

  @Get(':report/export')
  @AuditAction('report.export')
  async export(
    @Param('workspaceId') workspaceId: string,
    @Param('report') report: string,
    @Req() req: ReportRequest,
    @Query() query: Record<string, string | undefined>,
    @Res() res: Response,
  ) {
    const format = FORMATS[(query.format ?? '') as keyof typeof FORMATS];
    if (!format) throw new BadRequestException('format must be csv, xlsx or pdf');
    const { document } = await this.analytics.buildReport(workspaceId, report, req.membership!.role, query);
    // Optional column choice (export templates, D078): `columns=key1,key2`.
    const columns = (query.columns ?? '').split(',').map((c) => c.trim()).filter(Boolean).slice(0, 50);
    const file = await format.render(localizeDocument(selectColumns(document, columns), parseLang(query.lang)));
    const stamp = new Date().toISOString().slice(0, 10);
    res.set({
      'Content-Type': format.contentType,
      'Content-Length': String(file.length),
      'Content-Disposition': `attachment; filename="${report}-${stamp}.${query.format}"`,
      'Cache-Control': 'private, no-store',
      'X-Content-Type-Options': 'nosniff',
    });
    res.end(file);
  }
}
