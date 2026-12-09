import { TaskStatus } from '@prisma/client';
import { IsEnum } from 'class-validator';

/** Used by the assignee's own status control — forward-only (Pending -> In Progress -> Done), enforced in the service. */
export class UpdateTaskStatusDto {
  @IsEnum(TaskStatus)
  status!: TaskStatus;
}
