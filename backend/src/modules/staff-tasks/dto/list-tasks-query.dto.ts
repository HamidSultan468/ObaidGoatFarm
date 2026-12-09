import { IsIn, IsOptional, IsString, MaxLength } from 'class-validator';

/** 'OVERDUE' is a derived filter (status != DONE and dueAt in the past), not a real TaskStatus value. */
export class ListTasksQueryDto {
  @IsOptional()
  @IsIn(['PENDING', 'IN_PROGRESS', 'DONE', 'OVERDUE'])
  status?: 'PENDING' | 'IN_PROGRESS' | 'DONE' | 'OVERDUE';

  /// Matches the task title or the assignee's name.
  @IsOptional()
  @IsString()
  @MaxLength(80)
  search?: string;
}
