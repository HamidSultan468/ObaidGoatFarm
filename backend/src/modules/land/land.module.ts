import { Module } from '@nestjs/common';
import { AccountingModule } from '../accounting/accounting.module.js';
import { LandDealsService } from './land-deals.service.js';
import { LandController } from './land.controller.js';
import { LandService } from './land.service.js';

/** Land Management (Phase 07). Money flows through the ledger via JournalEntry.landParcelId. */
@Module({
  imports: [AccountingModule],
  controllers: [LandController],
  providers: [LandService, LandDealsService],
})
export class LandModule {}
