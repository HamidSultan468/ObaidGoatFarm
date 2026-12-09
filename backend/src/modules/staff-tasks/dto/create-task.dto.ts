import { TaskModule, TaskPriority } from '@prisma/client';
import { IsDateString, IsEnum, IsOptional, IsString, IsUUID, MaxLength, MinLength } from 'class-validator';

export class CreateTaskDto {
  @IsString()
  @MinLength(1)
  @MaxLength(140)
  title!: string;

  @IsOptional()
  @IsString()
  @MaxLength(2000)
  description?: string;

  @IsUUID()
  assignedToUserId!: string;

  @IsOptional()
  @IsEnum(TaskPriority)
  priority?: TaskPriority;

  @IsOptional()
  @IsEnum(TaskModule)
  module?: TaskModule;

  /// Combined date + time, as a single ISO datetime string (the client
  /// combines its separate "Due Date" and "Due Time" fields before sending).
  @IsDateString()
  dueAt!: string;
}
