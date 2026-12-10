import { Body, Controller, Delete, Get, Param, Patch, Post, Query, UseGuards } from '@nestjs/common';
import { AuditAction } from '../../common/decorators/audit-action.decorator.js';
import { CurrentUser, type AuthenticatedUser } from '../../common/decorators/current-user.decorator.js';
import { Roles } from '../../common/decorators/roles.decorator.js';
import { RolesGuard } from '../../common/guards/roles.guard.js';
import { WorkspaceGuard } from '../../common/guards/workspace.guard.js';
import { RECORD_MANAGERS, RECORD_WRITERS } from '../../common/roles/record-roles.js';
import { CreateFeedLogDto, FeedSummaryQueryDto, ListFeedLogsQueryDto, UpdateFeedLogDto } from './dto/feed-log.dto.js';
import { FeedLogsService } from './feed-logs.service.js';
import { Feature } from '../../common/decorators/feature.decorator.js';

/** Goat feeding log (2026-12-09, DECISIONS.md D074). */
@Feature('GOAT_FARM')
@Controller('workspaces/:workspaceId/feed-logs')
@UseGuards(WorkspaceGuard)
export class FeedLogsController {
  constructor(private readonly feedLogs: FeedLogsService) {}

  @Post()
  @UseGuards(RolesGuard)
  @Roles(...RECORD_WRITERS)
  @AuditAction('farm.feedLog.create')
  create(@Param('workspaceId') workspaceId: string, @CurrentUser() user: AuthenticatedUser, @Body() dto: CreateFeedLogDto) {
    return this.feedLogs.create(workspaceId, user.userId, dto);
  }

  @Get()
  findAll(@Param('workspaceId') workspaceId: string, @Query() query: ListFeedLogsQueryDto) {
    return this.feedLogs.findAll(workspaceId, query);
  }

  /** Total feed per day or week (`?by=day|week`), with the same filters as the list. */
  @Get('summary')
  summary(@Param('workspaceId') workspaceId: string, @Query() query: FeedSummaryQueryDto) {
    return this.feedLogs.summary(workspaceId, query);
  }

  @Patch(':feedLogId')
  @UseGuards(RolesGuard)
  @Roles(...RECORD_WRITERS)
  @AuditAction('farm.feedLog.update')
  update(@Param('workspaceId') workspaceId: string, @Param('feedLogId') feedLogId: string, @Body() dto: UpdateFeedLogDto) {
    return this.feedLogs.update(workspaceId, feedLogId, dto);
  }

  @Delete(':feedLogId')
  @UseGuards(RolesGuard)
  @Roles(...RECORD_MANAGERS)
  @AuditAction('farm.feedLog.delete')
  async remove(@Param('workspaceId') workspaceId: string, @Param('feedLogId') feedLogId: string) {
    await this.feedLogs.remove(workspaceId, feedLogId);
  }
}
