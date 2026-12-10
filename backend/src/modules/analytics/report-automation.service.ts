import { BadRequestException, ForbiddenException, Injectable, Logger, NotFoundException } from '@nestjs/common';
import type { ReportSchedule, WorkspaceRole } from '@prisma/client';
import { EncryptionService } from '../../common/crypto/encryption.service.js';
import { parseLang, type ExportLang } from '../../common/i18n/export-i18n.js';
import { PrismaService } from '../../prisma/prisma.service.js';
import { AnalyticsService } from './analytics.service.js';
import type { CreateExportTemplateDto, CreateReportScheduleDto, UpdateReportScheduleDto } from './dto/report-automation.dto.js';
import { toCsv } from './exporters/csv.exporter.js';
import { toPdf } from './exporters/pdf.exporter.js';
import { toXlsx } from './exporters/xlsx.exporter.js';
import {
  canOpenReport,
  MIME_TYPES,
  nextRunAt,
  periodQuery,
  REPORT_ACCESS,
  schedulePeriod,
  selectColumns,
  templateRange,
  type RangeKind,
  type ReportFormat,
} from './report-automation.util.js';
import { localizeDocument } from './report-localize.js';
import type { ReportDocument } from './report-table.js';

/** Files kept per schedule; older ones are removed as new ones are made. */
export const KEEP_FILES_PER_SCHEDULE = 30;

const listSchedule = (s: ReportSchedule) => s;

/**
 * Report automation (D077, D078): schedules that make report files on their
 * own, the files they made (shown in Saved Reports), and export templates
 * that export a saved choice in one tap. Every report still goes through
 * AnalyticsService.buildReport, so access rules and figures never differ.
 */
@Injectable()
export class ReportAutomationService {
  private readonly logger = new Logger(ReportAutomationService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly analytics: AnalyticsService,
    private readonly encryption: EncryptionService,
  ) {}

  private async roleOf(workspaceId: string, userId: string): Promise<WorkspaceRole | null> {
    const membership = await this.prisma.workspaceMembership.findFirst({ where: { workspaceId, userId, isActive: true } });
    return membership?.role ?? null;
  }

  private assertAccess(report: string, role: WorkspaceRole) {
    if (!REPORT_ACCESS[report]) throw new BadRequestException(`Unknown report "${report}"`);
    if (!canOpenReport(report, role)) throw new ForbiddenException('Your role cannot open this report');
  }

  async render(document: ReportDocument, format: ReportFormat, lang: ExportLang): Promise<Buffer> {
    const localized = localizeDocument(document, lang);
    if (format === 'csv') return toCsv(localized);
    if (format === 'xlsx') return toXlsx(localized);
    return toPdf(localized);
  }

  // --- Schedules ------------------------------------------------------------

  async createSchedule(workspaceId: string, userId: string, role: WorkspaceRole, dto: CreateReportScheduleDto) {
    this.assertAccess(dto.reportType, role);
    return this.prisma.reportSchedule.create({
      data: {
        workspaceId,
        reportType: dto.reportType,
        frequency: dto.frequency,
        timeOfDay: dto.timeOfDay,
        format: dto.format,
        lang: parseLang(dto.lang),
        nextRunAt: nextRunAt(dto.frequency, dto.timeOfDay, new Date()),
        createdByUserId: userId,
      },
    });
  }

  async listSchedules(workspaceId: string, role: WorkspaceRole) {
    const schedules = await this.prisma.reportSchedule.findMany({ where: { workspaceId }, orderBy: { createdAt: 'desc' } });
    return schedules.filter((s) => canOpenReport(s.reportType, role)).map(listSchedule);
  }

  async updateSchedule(workspaceId: string, id: string, role: WorkspaceRole, dto: UpdateReportScheduleDto) {
    const schedule = await this.prisma.reportSchedule.findFirst({ where: { id, workspaceId } });
    if (!schedule) throw new NotFoundException('Schedule not found');
    this.assertAccess(schedule.reportType, role);
    const frequency = dto.frequency ?? schedule.frequency;
    const timeOfDay = dto.timeOfDay ?? schedule.timeOfDay;
    return this.prisma.reportSchedule.update({
      where: { id },
      data: {
        frequency,
        timeOfDay,
        format: dto.format,
        lang: dto.lang ? parseLang(dto.lang) : undefined,
        isActive: dto.isActive,
        nextRunAt: dto.frequency || dto.timeOfDay || dto.isActive === true ? nextRunAt(frequency, timeOfDay, new Date()) : undefined,
      },
    });
  }

  async deleteSchedule(workspaceId: string, id: string, role: WorkspaceRole) {
    const schedule = await this.prisma.reportSchedule.findFirst({ where: { id, workspaceId } });
    if (!schedule) throw new NotFoundException('Schedule not found');
    this.assertAccess(schedule.reportType, role);
    await this.prisma.reportSchedule.delete({ where: { id } });
  }

  /** Makes the file of one schedule for the period ending before [runAt]; returns the stored file id. */
  async runSchedule(schedule: ReportSchedule, runAt = new Date()) {
    const role = await this.roleOf(schedule.workspaceId, schedule.createdByUserId);
    if (!role || !canOpenReport(schedule.reportType, role)) {
      throw new ForbiddenException('The person who set up this schedule can no longer open this report');
    }
    const period = schedulePeriod(schedule.frequency, runAt);
    const { document } = await this.analytics.buildReport(schedule.workspaceId, schedule.reportType, role, periodQuery(schedule.reportType, period));
    const format = schedule.format as ReportFormat;
    const bytes = await this.render(document, format, parseLang(schedule.lang));
    const label = schedule.reportType === 'trial-balance' ? runAt.toISOString().slice(0, 10) : period.from === period.to ? period.from : `${period.from}_${period.to}`;
    const file = await this.prisma.generatedReport.create({
      data: {
        workspaceId: schedule.workspaceId,
        scheduleId: schedule.id,
        reportType: schedule.reportType,
        format,
        fileName: `${schedule.reportType}-${label}.${format}`,
        mimeType: MIME_TYPES[format],
        sizeBytes: bytes.length,
        data: new Uint8Array(this.encryption.encryptBuffer(bytes)),
        periodFrom: schedule.reportType === 'trial-balance' ? null : period.from,
        periodTo: period.to,
      },
      select: { id: true },
    });
    // Keep the newest files of this schedule only.
    const old = await this.prisma.generatedReport.findMany({
      where: { scheduleId: schedule.id },
      orderBy: { createdAt: 'desc' },
      skip: KEEP_FILES_PER_SCHEDULE,
      select: { id: true },
    });
    if (old.length > 0) await this.prisma.generatedReport.deleteMany({ where: { id: { in: old.map((o) => o.id) } } });
    return file.id;
  }

  /** The worker's pass: every active schedule whose time has come. One failing never stops the others. */
  async runDueSchedules(now = new Date()): Promise<number> {
    const due = await this.prisma.reportSchedule.findMany({ where: { isActive: true, nextRunAt: { lte: now } } });
    let made = 0;
    for (const schedule of due) {
      // Move on first, so a slow or failing report never runs twice for the same slot.
      await this.prisma.reportSchedule.update({ where: { id: schedule.id }, data: { nextRunAt: nextRunAt(schedule.frequency, schedule.timeOfDay, now), lastRunAt: now } });
      try {
        await this.runSchedule(schedule, now);
        await this.prisma.reportSchedule.update({ where: { id: schedule.id }, data: { lastError: null } });
        made++;
      } catch (error) {
        const message = (error as Error).message.slice(0, 300);
        this.logger.error(`Report schedule ${schedule.id} failed: ${message}`);
        await this.prisma.reportSchedule.update({ where: { id: schedule.id }, data: { lastError: message } });
      }
    }
    return made;
  }

  /** Run a schedule now (the "Make it now" button); also tests it. */
  async runScheduleNow(workspaceId: string, id: string, role: WorkspaceRole) {
    const schedule = await this.prisma.reportSchedule.findFirst({ where: { id, workspaceId } });
    if (!schedule) throw new NotFoundException('Schedule not found');
    this.assertAccess(schedule.reportType, role);
    const fileId = await this.runSchedule(schedule);
    await this.prisma.reportSchedule.update({ where: { id }, data: { lastRunAt: new Date(), lastError: null } });
    return { fileId };
  }

  // --- Generated files ------------------------------------------------------

  async listFiles(workspaceId: string, role: WorkspaceRole) {
    const files = await this.prisma.generatedReport.findMany({
      where: { workspaceId },
      orderBy: { createdAt: 'desc' },
      take: 100,
      select: { id: true, scheduleId: true, reportType: true, format: true, fileName: true, sizeBytes: true, periodFrom: true, periodTo: true, createdAt: true },
    });
    return files.filter((f) => canOpenReport(f.reportType, role));
  }

  async readFile(workspaceId: string, id: string, role: WorkspaceRole) {
    const file = await this.prisma.generatedReport.findFirst({ where: { id, workspaceId } });
    if (!file) throw new NotFoundException('Report file not found');
    this.assertAccess(file.reportType, role);
    return { fileName: file.fileName, mimeType: file.mimeType, bytes: this.encryption.decryptBuffer(Buffer.from(file.data)) };
  }

  async deleteFile(workspaceId: string, id: string, role: WorkspaceRole) {
    const file = await this.prisma.generatedReport.findFirst({ where: { id, workspaceId } });
    if (!file) throw new NotFoundException('Report file not found');
    this.assertAccess(file.reportType, role);
    await this.prisma.generatedReport.delete({ where: { id } });
  }

  // --- Export templates -----------------------------------------------------

  async createTemplate(workspaceId: string, userId: string, role: WorkspaceRole, dto: CreateExportTemplateDto) {
    this.assertAccess(dto.reportType, role);
    if (dto.rangeKind === 'CUSTOM' && (!dto.rangeFrom || !dto.rangeTo || dto.rangeTo < dto.rangeFrom)) {
      throw new BadRequestException('A fixed range needs a start and an end on or after it');
    }
    return this.prisma.exportTemplate.create({
      data: {
        workspaceId,
        name: dto.name.trim(),
        reportType: dto.reportType,
        columns: [...new Set(dto.columns ?? [])],
        rangeKind: dto.rangeKind,
        rangeFrom: dto.rangeKind === 'CUSTOM' ? new Date(dto.rangeFrom!) : null,
        rangeTo: dto.rangeKind === 'CUSTOM' ? new Date(dto.rangeTo!) : null,
        format: dto.format,
        createdByUserId: userId,
      },
    });
  }

  async listTemplates(workspaceId: string, role: WorkspaceRole) {
    const templates = await this.prisma.exportTemplate.findMany({ where: { workspaceId }, orderBy: { createdAt: 'desc' } });
    return templates.filter((t) => canOpenReport(t.reportType, role));
  }

  async deleteTemplate(workspaceId: string, id: string, role: WorkspaceRole) {
    const template = await this.prisma.exportTemplate.findFirst({ where: { id, workspaceId } });
    if (!template) throw new NotFoundException('Export template not found');
    this.assertAccess(template.reportType, role);
    await this.prisma.exportTemplate.delete({ where: { id } });
  }

  /** One tap: the template's report, columns, range (moved to today) and format. */
  async exportTemplate(workspaceId: string, id: string, role: WorkspaceRole, lang?: string) {
    const template = await this.prisma.exportTemplate.findFirst({ where: { id, workspaceId } });
    if (!template) throw new NotFoundException('Export template not found');
    this.assertAccess(template.reportType, role);
    const period = templateRange(template.rangeKind as RangeKind, new Date(), { from: template.rangeFrom, to: template.rangeTo });
    const { document } = await this.analytics.buildReport(workspaceId, template.reportType, role, periodQuery(template.reportType, period));
    const format = template.format as ReportFormat;
    const columns = Array.isArray(template.columns) ? (template.columns as string[]) : [];
    const bytes = await this.render(selectColumns(document, columns), format, parseLang(lang));
    const stamp = new Date().toISOString().slice(0, 10);
    return { fileName: `${template.reportType}-${stamp}.${format}`, mimeType: MIME_TYPES[format], bytes };
  }
}
