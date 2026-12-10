import { Injectable, Logger } from '@nestjs/common';
import { Cron, CronExpression } from '@nestjs/schedule';
import { ReportAutomationService } from './report-automation.service.js';

/** Makes the scheduled report files whose time has come (D077), checked every 5 minutes. */
@Injectable()
export class ReportAutomationScheduler {
  private readonly logger = new Logger(ReportAutomationScheduler.name);
  private running = false;

  constructor(private readonly automation: ReportAutomationService) {}

  @Cron(CronExpression.EVERY_5_MINUTES)
  async run() {
    if (this.running) return;
    this.running = true;
    try {
      const made = await this.automation.runDueSchedules();
      if (made > 0) this.logger.log(`Scheduled reports: made ${made} file(s)`);
    } catch (error) {
      this.logger.error(`Scheduled reports failed: ${(error as Error).message}`);
    } finally {
      this.running = false;
    }
  }
}
