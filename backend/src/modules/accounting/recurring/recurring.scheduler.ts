import { Injectable, Logger, type OnApplicationBootstrap } from '@nestjs/common';
import { Cron } from '@nestjs/schedule';
import { RecurringService } from './recurring.service.js';

/**
 * The daily worker for recurring income/expense (D076): every day just after
 * midnight, and once when the server starts (so a day the server was off is
 * caught up), every due template of every workspace is posted. The app also
 * asks for its own workspace when it opens. The run's unique key keeps all
 * three from ever posting the same due date twice.
 */
@Injectable()
export class RecurringScheduler implements OnApplicationBootstrap {
  private readonly logger = new Logger(RecurringScheduler.name);
  private running = false;

  constructor(private readonly recurring: RecurringService) {}

  onApplicationBootstrap() {
    // Not awaited: starting the server never waits on, or fails because of, this pass.
    void this.runDaily();
  }

  @Cron('5 0 * * *')
  async runDaily() {
    if (this.running) return;
    this.running = true;
    try {
      const posted = await this.recurring.runDue();
      if (posted > 0) this.logger.log(`Recurring: posted ${posted} due entr${posted === 1 ? 'y' : 'ies'}`);
    } catch (error) {
      this.logger.error(`Recurring run failed: ${(error as Error).message}`);
    } finally {
      this.running = false;
    }
  }
}
