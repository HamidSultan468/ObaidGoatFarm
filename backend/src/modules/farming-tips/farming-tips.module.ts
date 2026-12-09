import { Module } from '@nestjs/common';
import { FarmingTipsController } from './farming-tips.controller.js';
import { FarmingTipsService } from './farming-tips.service.js';

@Module({
  controllers: [FarmingTipsController],
  providers: [FarmingTipsService],
})
export class FarmingTipsModule {}
