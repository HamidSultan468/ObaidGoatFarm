import type { WorkspaceRole } from '@prisma/client';

export type DashboardWidgetSize = 'SMALL' | 'MEDIUM' | 'LARGE' | 'FULL_WIDTH';

export interface DashboardWidgetDef {
  id: string;
  defaultColumn: number;
  defaultOrder: number;
  defaultSize: DashboardWidgetSize;
  /** Roles that may ever see this widget — omitted means every role. Enforced server-side on every read/write, not just at reset. */
  allowedRoles?: WorkspaceRole[];
}

/** The app's built-in default dashboard — used when neither the user nor the workspace has saved a layout. */
export const DASHBOARD_WIDGETS: DashboardWidgetDef[] = [
  { id: 'kpi_row', defaultColumn: 0, defaultOrder: -1, defaultSize: 'FULL_WIDTH' },
  { id: 'financial_report', defaultColumn: 0, defaultOrder: 0, defaultSize: 'FULL_WIDTH', allowedRoles: ['OWNER', 'ADMIN', 'MANAGER', 'ACCOUNTANT'] },
  { id: 'top_expenses', defaultColumn: 1, defaultOrder: 0, defaultSize: 'MEDIUM', allowedRoles: ['OWNER', 'ADMIN', 'MANAGER', 'ACCOUNTANT'] },
  { id: 'quick_actions', defaultColumn: 0, defaultOrder: 1, defaultSize: 'MEDIUM' },
  { id: 'weather', defaultColumn: 1, defaultOrder: 1, defaultSize: 'MEDIUM' },
  { id: 'notifications', defaultColumn: 0, defaultOrder: 2, defaultSize: 'MEDIUM' },
  { id: 'recent_transactions', defaultColumn: 1, defaultOrder: 3, defaultSize: 'MEDIUM' },
  { id: 'goat_farm', defaultColumn: 0, defaultOrder: 4, defaultSize: 'MEDIUM' },
  { id: 'agriculture', defaultColumn: 1, defaultOrder: 4, defaultSize: 'MEDIUM' },
  { id: 'milk_record', defaultColumn: 0, defaultOrder: 5, defaultSize: 'MEDIUM' },
  { id: 'inventory', defaultColumn: 1, defaultOrder: 5, defaultSize: 'MEDIUM' },
  { id: 'top_businesses', defaultColumn: 0, defaultOrder: 6, defaultSize: 'LARGE' },
];

export const WIDGET_IDS = DASHBOARD_WIDGETS.map((w) => w.id);
