import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service.js';
import type { CreateSavedReportDto } from './dto/create-saved-report.dto.js';

/**
 * A saved report is a name plus a report type and its query params — opening
 * it re-runs the real report through the existing, already role-gated
 * `/analytics/:report` endpoint. It never stores a snapshot of the figures
 * themselves, so it can never go stale or show numbers that silently drift
 * from what the live ledger would say today.
 */
@Injectable()
export class SavedReportsService {
  constructor(private readonly prisma: PrismaService) {}

  create(workspaceId: string, userId: string, dto: CreateSavedReportDto) {
    return this.prisma.savedReport.create({
      data: { workspaceId, name: dto.name, reportType: dto.reportType, params: dto.params ?? {}, createdByUserId: userId },
    });
  }

  findAll(workspaceId: string) {
    return this.prisma.savedReport.findMany({ where: { workspaceId }, orderBy: { createdAt: 'desc' } });
  }

  async delete(workspaceId: string, id: string) {
    const existing = await this.prisma.savedReport.findUnique({ where: { id } });
    if (!existing || existing.workspaceId !== workspaceId) throw new NotFoundException('Saved report not found');
    await this.prisma.savedReport.delete({ where: { id } });
  }
}
