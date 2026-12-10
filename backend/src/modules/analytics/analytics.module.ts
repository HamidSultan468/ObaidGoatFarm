import { Module } from '@nestjs/common';
import { AccountingModule } from '../accounting/accounting.module.js';
import { AnalyticsController } from './analytics.controller.js';
import { AnalyticsService } from './analytics.service.js';
import { ReportAutomationController } from './report-automation.controller.js';
import { ReportAutomationScheduler } from './report-automation.scheduler.js';
import { ReportAutomationService } from './report-automation.service.js';

/** Reporting & Analytics (Phase 12): cross-module reports with CSV / Excel / PDF export. */
@Module({
  imports: [AccountingModule],
  controllers: [AnalyticsController, ReportAutomationController],
  providers: [AnalyticsService, ReportAutomationService, ReportAutomationScheduler],
})
export class AnalyticsModule {}
