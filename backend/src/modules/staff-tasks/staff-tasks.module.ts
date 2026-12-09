import { Module } from '@nestjs/common';
import { NotificationsModule } from '../notifications/notifications.module.js';
import { StaffTasksController } from './staff-tasks.controller.js';
import { StaffTasksService } from './staff-tasks.service.js';

/** Staff Task Assignment (2026-11-06). */
@Module({
  imports: [NotificationsModule],
  controllers: [StaffTasksController],
  providers: [StaffTasksService],
})
export class StaffTasksModule {}
