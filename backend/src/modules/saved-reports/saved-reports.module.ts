import { Module } from '@nestjs/common';
import { SavedReportsController } from './saved-reports.controller.js';
import { SavedReportsService } from './saved-reports.service.js';

@Module({
  controllers: [SavedReportsController],
  providers: [SavedReportsService],
})
export class SavedReportsModule {}
