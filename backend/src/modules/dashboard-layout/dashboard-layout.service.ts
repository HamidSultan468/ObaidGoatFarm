import { Injectable } from '@nestjs/common';
import type { WorkspaceRole } from '@prisma/client';
import { PrismaService } from '../../prisma/prisma.service.js';
import { DASHBOARD_WIDGETS, WIDGET_IDS, type DashboardWidgetDef } from './dashboard-widgets.config.js';
import type { LayoutItemDto } from './dto/layout-item.dto.js';

export interface LayoutEntry {
  widgetId: string;
  positionOrder: number;
  column: number;
  size: string;
  isVisible: boolean;
}

/**
 * Dashboard customization: resolves what a member sees — their own saved
 * layout, else the workspace's OWNER-set default, else the app's built-in
 * default — always filtered to widgets their role may ever see (never
 * shown even via Reset, per the spec).
 */
@Injectable()
export class DashboardLayoutService {
  constructor(private readonly prisma: PrismaService) {}

  private allowedWidgetsFor(role: WorkspaceRole): DashboardWidgetDef[] {
    return DASHBOARD_WIDGETS.filter((w) => !w.allowedRoles || w.allowedRoles.includes(role));
  }

  async getLayout(workspaceId: string, userId: string, role: WorkspaceRole): Promise<LayoutEntry[]> {
    const allowed = this.allowedWidgetsFor(role);
    const allowedIds = new Set(allowed.map((w) => w.id));

    const userRows = await this.prisma.userDashboardLayout.findMany({ where: { userId, workspaceId } });
    if (userRows.length > 0) {
      return this.fillGaps(userRows.filter((r) => allowedIds.has(r.widgetId)), allowed);
    }

    const defaultRows = await this.prisma.workspaceDefaultDashboardLayout.findMany({ where: { workspaceId } });
    if (defaultRows.length > 0) {
      return this.fillGaps(defaultRows.filter((r) => allowedIds.has(r.widgetId)), allowed);
    }

    return this.builtInDefault(allowed);
  }

  async saveLayout(workspaceId: string, userId: string, role: WorkspaceRole, items: LayoutItemDto[]): Promise<LayoutEntry[]> {
    const allowedIds = new Set(this.allowedWidgetsFor(role).map((w) => w.id));
    const filtered = items.filter((item) => allowedIds.has(item.widgetId));

    await this.prisma.$transaction([
      this.prisma.userDashboardLayout.deleteMany({ where: { userId, workspaceId } }),
      ...filtered.map((item) =>
        this.prisma.userDashboardLayout.create({
          data: { userId, workspaceId, widgetId: item.widgetId, positionOrder: item.positionOrder, column: item.column, size: item.size, isVisible: item.isVisible },
        }),
      ),
    ]);
    return this.getLayout(workspaceId, userId, role);
  }

  async resetLayout(workspaceId: string, userId: string, role: WorkspaceRole): Promise<LayoutEntry[]> {
    await this.prisma.userDashboardLayout.deleteMany({ where: { userId, workspaceId } });
    return this.getLayout(workspaceId, userId, role);
  }

  /** OWNER-only: sets the fallback layout for every member who hasn't customized their own. */
  async setWorkspaceDefault(workspaceId: string, items: LayoutItemDto[]): Promise<LayoutEntry[]> {
    const filtered = items.filter((item) => WIDGET_IDS.includes(item.widgetId));
    await this.prisma.$transaction([
      this.prisma.workspaceDefaultDashboardLayout.deleteMany({ where: { workspaceId } }),
      ...filtered.map((item) =>
        this.prisma.workspaceDefaultDashboardLayout.create({
          data: { workspaceId, widgetId: item.widgetId, positionOrder: item.positionOrder, column: item.column, size: item.size, isVisible: item.isVisible },
        }),
      ),
    ]);
    return filtered.map((item) => ({ ...item }));
  }

  private builtInDefault(allowed: DashboardWidgetDef[]): LayoutEntry[] {
    return allowed.map((w) => ({ widgetId: w.id, positionOrder: w.defaultOrder, column: w.defaultColumn, size: w.defaultSize, isVisible: true }));
  }

  /** A widget added to DASHBOARD_WIDGETS after a layout was saved still shows up — appended, visible, at its built-in default position. */
  private fillGaps(rows: { widgetId: string; positionOrder: number; column: number; size: string; isVisible: boolean }[], allowed: DashboardWidgetDef[]): LayoutEntry[] {
    const covered = new Set(rows.map((r) => r.widgetId));
    const extra = allowed
      .filter((w) => !covered.has(w.id))
      .map((w) => ({ widgetId: w.id, positionOrder: 1000 + w.defaultOrder, column: w.defaultColumn, size: w.defaultSize, isVisible: true }));
    return [...rows.map((r) => ({ widgetId: r.widgetId, positionOrder: r.positionOrder, column: r.column, size: r.size, isVisible: r.isVisible })), ...extra];
  }
}
