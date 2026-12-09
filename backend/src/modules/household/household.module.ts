import { Module } from '@nestjs/common';
import { AccountingModule } from '../accounting/accounting.module.js';
import { HouseholdController } from './household.controller.js';
import { HouseholdService } from './household.service.js';

@Module({
  imports: [AccountingModule],
  controllers: [HouseholdController],
  providers: [HouseholdService],
})
export class HouseholdModule {}
