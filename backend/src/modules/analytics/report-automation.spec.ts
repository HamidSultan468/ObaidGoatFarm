import { ForbiddenException } from '@nestjs/common';
import { describe, expect, it, vi } from 'vitest';
import { ReportAutomationService } from './report-automation.service.js';
import { chartFor, nextRunAt, schedulePeriod, selectColumns, templateRange } from './report-automation.util.js';
import type { ReportDocument } from './report-table.js';

const doc = (sections: ReportDocument['sections']): ReportDocument => ({ title: 'Report', workspaceName: 'Farm', period: '', generatedAt: new Date(), sections });
const money = (key: string, label: string) => ({ key, label, type: 'money' as const });

describe('a chart for every report, from its real rows', () => {
  it('financial summary: income and expenses per month', () => {
    const chart = chartFor('financial-summary', doc([
      { title: 'Summary', columns: [{ key: 'metric', label: 'Metric', type: 'text' }], rows: [] },
      { title: 'Monthly trend', columns: [{ key: 'month', label: 'Month', type: 'text' }, money('income', 'Income'), money('expense', 'Expenses')], rows: [{ month: '2026-11', income: '1000.5', expense: '200' }] },
    ]));
    expect(chart).toEqual({ title: 'Monthly trend', labels: ['2026-11'], series: [{ key: 'income', label: 'Income', values: ['1000.50'] }, { key: 'expense', label: 'Expenses', values: ['200.00'] }] });
  });

  it('balance sheet: one bar per part, from its total', () => {
    const part = (title: string, balance: string) => ({ title, columns: [money('balance', 'Balance')], rows: [{ balance }], totals: { balance } });
    const chart = chartFor('balance-sheet', doc([part('Assets', '500000'), part('Liabilities', '300000'), part('Equity', '200000')]));
    expect(chart?.labels).toEqual(['Assets', 'Liabilities', 'Equity']);
    expect(chart?.series[0].values).toEqual(['500000.00', '300000.00', '200000.00']);
  });

  it('land, trial balance, farm, growth, operations and audit each get their own chart; the largest first, at most 10', () => {
    const parcels = Array.from({ length: 12 }, (_, i) => ({ name: `P${i}`, income: String(i * 100), expense: '0' }));
    const land = chartFor('land', doc([{ title: 'By parcel', columns: [{ key: 'name', label: 'Land', type: 'text' }, money('income', 'Income'), money('expense', 'Expenses')], rows: parcels }]));
    expect(land?.labels.length).toBe(10);
    expect(land?.labels[0]).toBe('P11');
    expect(chartFor('trial-balance', doc([{ title: 'TB', columns: [{ key: 'name', label: 'A', type: 'text' }, money('debit', 'Dr'), money('credit', 'Cr')], rows: [{ name: 'Cash', debit: '5', credit: '0' }] }]))?.series.length).toBe(2);
    expect(chartFor('animal-growth', doc([{ title: 'Gain', columns: [{ key: 'tagNumber', label: 'Tag', type: 'text' }, { key: 'adg', label: 'g/day', type: 'decimal' }], rows: [{ tagNumber: 'G1', adg: '85.5' }] }]))?.series[0].values).toEqual(['85.5']);
    const audit = chartFor('audit-log', doc([{ title: 'Actions', columns: [{ key: 'action', label: 'Action', type: 'text' }], rows: [{ action: 'a' }, { action: 'b' }, { action: 'a' }] }]));
    expect(audit?.labels).toEqual(['a', 'b']);
    expect(audit?.series[0].values).toEqual(['2', '1']);
    expect(chartFor('operations', doc([{ title: 'By member', columns: [{ key: 'user', label: 'Member', type: 'text' }, { key: 'actions', label: 'Actions', type: 'number' }], rows: [{ user: 'Ali', actions: 4 }] }]))?.labels).toEqual(['Ali']);
    expect(chartFor('farm-performance', doc([{ title: 'Herd', columns: [{ key: 'metric', label: 'M', type: 'text' }, { key: 'value', label: 'V', type: 'number' }], rows: [{ metric: 'Born', value: 3 }] }]))?.labels).toEqual(['Born']);
  });

  it('no rows: no chart (the app says there is nothing to draw)', () => {
    expect(chartFor('land', doc([{ title: 'By parcel', columns: [money('income', 'Income')], rows: [] }]))).toBeNull();
  });
});

describe('export template columns', () => {
  it('keeps only the chosen columns, in every row and the totals; empty keeps all', () => {
    const d = doc([{ title: 'By parcel', columns: [{ key: 'name', label: 'Land', type: 'text' }, money('income', 'Income'), money('expense', 'Expenses')], rows: [{ name: 'N', income: '5', expense: '1' }], totals: { name: null, income: '5', expense: '1' } }]);
    const picked = selectColumns(d, ['name', 'income']);
    expect(picked.sections[0].columns.map((c) => c.key)).toEqual(['name', 'income']);
    expect(picked.sections[0].rows[0]).toEqual({ name: 'N', income: '5' });
    expect(picked.sections[0].totals).toEqual({ name: null, income: '5' });
    expect(selectColumns(d, [])).toBe(d);
  });
});

describe('periods and times', () => {
  const wed = new Date(2026, 11, 9, 21, 30); // Wed 9 Dec 2026, 21:30 local

  it('daily = yesterday, weekly = the last 7 days, monthly = last month', () => {
    expect(schedulePeriod('DAILY', wed)).toEqual({ from: '2026-12-08', to: '2026-12-08' });
    expect(schedulePeriod('WEEKLY', wed)).toEqual({ from: '2026-12-02', to: '2026-12-08' });
    expect(schedulePeriod('MONTHLY', wed)).toEqual({ from: '2026-11-01', to: '2026-11-30' });
  });

  it('next run: later today or tomorrow; Mondays; the 1st', () => {
    expect(nextRunAt('DAILY', '22:00', wed)).toEqual(new Date(2026, 11, 9, 22, 0));
    expect(nextRunAt('DAILY', '07:00', wed)).toEqual(new Date(2026, 11, 10, 7, 0));
    expect(nextRunAt('WEEKLY', '07:00', wed)).toEqual(new Date(2026, 11, 14, 7, 0));
    expect(nextRunAt('MONTHLY', '07:00', wed)).toEqual(new Date(2027, 0, 1, 7, 0));
  });

  it('template ranges move with the calendar; fixed ones keep their dates', () => {
    expect(templateRange('THIS_MONTH', wed)).toEqual({ from: '2026-12-01', to: '2026-12-09' });
    expect(templateRange('LAST_7_DAYS', wed)).toEqual({ from: '2026-12-03', to: '2026-12-09' });
    expect(templateRange('CUSTOM', wed, { from: new Date(2026, 0, 1), to: new Date(2026, 5, 30) })).toEqual({ from: '2026-01-01', to: '2026-06-30' });
  });
});

function build() {
  const schedule = { id: 's1', workspaceId: 'w1', reportType: 'land', frequency: 'DAILY', timeOfDay: '21:00', format: 'csv', lang: 'en', isActive: true, nextRunAt: new Date(2026, 11, 9, 21, 0), createdByUserId: 'u1' };
  const prisma = {
    workspaceMembership: { findFirst: vi.fn().mockResolvedValue({ role: 'OWNER' }) },
    reportSchedule: {
      findMany: vi.fn().mockResolvedValue([schedule]),
      findFirst: vi.fn().mockResolvedValue(schedule),
      update: vi.fn().mockResolvedValue({}),
    },
    generatedReport: {
      create: vi.fn().mockResolvedValue({ id: 'f1' }),
      findMany: vi.fn().mockResolvedValue([]),
      deleteMany: vi.fn().mockResolvedValue({}),
    },
    exportTemplate: {
      findFirst: vi.fn().mockResolvedValue({ id: 't1', workspaceId: 'w1', reportType: 'land', columns: ['name'], rangeKind: 'THIS_MONTH', rangeFrom: null, rangeTo: null, format: 'csv' }),
    },
  };
  const analytics = {
    buildReport: vi.fn().mockResolvedValue({ document: doc([{ title: 'By parcel', columns: [{ key: 'name', label: 'Land', type: 'text' }, money('income', 'Income')], rows: [{ name: 'North field', income: '10' }] }]) }),
  };
  const encryption = { encryptBuffer: vi.fn((b: Buffer) => Buffer.concat([Buffer.from('ENC:'), b])), decryptBuffer: vi.fn() };
  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  return { service: new ReportAutomationService(prisma as any, analytics as any, encryption as any), prisma, analytics, encryption, schedule };
}

describe('ReportAutomationService', () => {
  it('a due schedule moves to its next time first, then makes an encrypted file of yesterday', async () => {
    const { service, prisma, analytics, encryption } = build();
    const now = new Date(2026, 11, 9, 21, 2);
    expect(await service.runDueSchedules(now)).toBe(1);
    expect(prisma.reportSchedule.update.mock.calls[0][0].data.nextRunAt).toEqual(new Date(2026, 11, 10, 21, 0));
    expect(analytics.buildReport).toHaveBeenCalledWith('w1', 'land', 'OWNER', { from: '2026-12-08', to: '2026-12-08' });
    expect(encryption.encryptBuffer).toHaveBeenCalled();
    const created = prisma.generatedReport.create.mock.calls[0][0].data;
    expect(created).toMatchObject({ workspaceId: 'w1', scheduleId: 's1', format: 'csv', fileName: 'land-2026-12-08.csv', periodFrom: '2026-12-08' });
    expect(Buffer.from(created.data).subarray(0, 4).toString()).toBe('ENC:');
  });

  it('a failing schedule records why, and the others still run', async () => {
    const { service, prisma, analytics, schedule } = build();
    prisma.reportSchedule.findMany.mockResolvedValue([schedule, { ...schedule, id: 's2' }]);
    analytics.buildReport.mockRejectedValueOnce(new Error('boom'));
    expect(await service.runDueSchedules(new Date(2026, 11, 9, 21, 2))).toBe(1);
    expect(prisma.reportSchedule.update).toHaveBeenCalledWith({ where: { id: 's1' }, data: { lastError: 'boom' } });
  });

  it('the creator must still be allowed to open the report', async () => {
    const { service, prisma, schedule } = build();
    prisma.workspaceMembership.findFirst.mockResolvedValue({ role: 'STAFF' });
    await expect(service.runSchedule(schedule as never)).rejects.toBeInstanceOf(ForbiddenException);
  });

  it('a member cannot schedule a report their role cannot open', async () => {
    const { service } = build();
    await expect(service.createSchedule('w1', 'u1', 'STAFF', { reportType: 'land', frequency: 'DAILY', timeOfDay: '21:00', format: 'pdf' })).rejects.toBeInstanceOf(ForbiddenException);
  });

  it('a template exports its columns for its range, moved to today', async () => {
    const { service, analytics } = build();
    const file = await service.exportTemplate('w1', 't1', 'OWNER');
    const query = analytics.buildReport.mock.calls[0][3];
    expect(query.from.slice(8)).toBe('01'); // THIS_MONTH starts on the 1st
    const csv = file.bytes.toString('utf8');
    expect(csv).toContain('North field');
    expect(csv).not.toContain('Income');
    expect(file.fileName).toMatch(/^land-\d{4}-\d{2}-\d{2}\.csv$/);
  });
});
