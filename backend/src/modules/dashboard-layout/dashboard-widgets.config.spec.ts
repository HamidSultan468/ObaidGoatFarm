import { describe, expect, it } from 'vitest';
import { DASHBOARD_WIDGETS, WIDGET_IDS } from './dashboard-widgets.config.js';

describe('dashboard widget catalogue', () => {
  it('has unique ids', () => {
    expect(new Set(WIDGET_IDS).size).toBe(WIDGET_IDS.length);
  });

  it('shows the key figures first, as a full-width block anyone can see', () => {
    const kpi = DASHBOARD_WIDGETS.find((w) => w.id === 'kpi_row');
    expect(kpi?.defaultSize).toBe('FULL_WIDTH');
    expect(kpi?.allowedRoles).toBeUndefined();
    const fullWidth = DASHBOARD_WIDGETS.filter((w) => w.defaultSize === 'FULL_WIDTH');
    expect(Math.min(...fullWidth.map((w) => w.defaultOrder))).toBe(kpi?.defaultOrder);
  });

  it('has ONE notifications panel (staff and customer notifications were merged into it)', () => {
    expect(WIDGET_IDS).toContain('notifications');
    expect(WIDGET_IDS).not.toContain('staff_notifications');
    expect(WIDGET_IDS).not.toContain('customer_supplier_notifications');
  });
});
