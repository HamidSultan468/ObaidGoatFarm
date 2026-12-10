import { Module } from '@nestjs/common';
import { FeedLogsController } from './feed-logs.controller.js';
import { FeedLogsService } from './feed-logs.service.js';

@Module({
  controllers: [FeedLogsController],
  providers: [FeedLogsService],
})
export class FeedLogsModule {}
