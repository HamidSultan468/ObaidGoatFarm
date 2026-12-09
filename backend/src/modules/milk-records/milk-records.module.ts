import { Module } from '@nestjs/common';
import { MilkRecordsController } from './milk-records.controller.js';
import { MilkRecordsService } from './milk-records.service.js';

@Module({
  controllers: [MilkRecordsController],
  providers: [MilkRecordsService],
})
export class MilkRecordsModule {}
