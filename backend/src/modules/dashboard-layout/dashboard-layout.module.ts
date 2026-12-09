import { Module } from '@nestjs/common';
import { DashboardLayoutController } from './dashboard-layout.controller.js';
import { DashboardLayoutService } from './dashboard-layout.service.js';

@Module({
  controllers: [DashboardLayoutController],
  providers: [DashboardLayoutService],
})
export class DashboardLayoutModule {}
