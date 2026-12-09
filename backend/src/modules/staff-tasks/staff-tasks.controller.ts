import { Body, Controller, Delete, Get, Param, Patch, Post, Query, Req, UseGuards } from '@nestjs/common';
import type { Request } from 'express';
import { AuditAction } from '../../common/decorators/audit-action.decorator.js';
import { CurrentUser, type AuthenticatedUser } from '../../common/decorators/current-user.decorator.js';
import { Roles } from '../../common/decorators/roles.decorator.js';
import { RolesGuard } from '../../common/guards/roles.guard.js';
import type { WorkspaceMembershipContext } from '../../common/guards/workspace.guard.js';
import { WorkspaceGuard } from '../../common/guards/workspace.guard.js';
import { CreateTaskDto } from './dto/create-task.dto.js';
import { ListTasksQueryDto } from './dto/list-tasks-query.dto.js';
import { UpdateTaskDto } from './dto/update-task.dto.js';
import { UpdateTaskStatusDto } from './dto/update-task-status.dto.js';
import { StaffTasksService } from './staff-tasks.service.js';

type TaskRequest = Request & { membership?: WorkspaceMembershipContext };

/** Staff Task Assignment (2026-11-06) — see DECISIONS.md for the role matrix. */
@Controller('workspaces/:workspaceId/staff-tasks')
@UseGuards(WorkspaceGuard)
export class StaffTasksController {
  constructor(private readonly staffTasks: StaffTasksService) {}

  @Post()
  @UseGuards(RolesGuard)
  @Roles('OWNER', 'ADMIN')
  @AuditAction('staffTask.create')
  create(@Param('workspaceId') workspaceId: string, @CurrentUser() user: AuthenticatedUser, @Body() dto: CreateTaskDto) {
    return this.staffTasks.create(workspaceId, user.userId, dto);
  }

  @Get()
  findAll(
    @Param('workspaceId') workspaceId: string,
    @CurrentUser() user: AuthenticatedUser,
    @Req() req: TaskRequest,
    @Query() query: ListTasksQueryDto,
  ) {
    return this.staffTasks.findAll(workspaceId, user.userId, req.membership!.role, query);
  }

  @Get(':taskId')
  findOne(
    @Param('workspaceId') workspaceId: string,
    @Param('taskId') taskId: string,
    @CurrentUser() user: AuthenticatedUser,
    @Req() req: TaskRequest,
  ) {
    return this.staffTasks.findOne(workspaceId, user.userId, req.membership!.role, taskId);
  }

  @Patch(':taskId')
  @UseGuards(RolesGuard)
  @Roles('OWNER', 'ADMIN')
  @AuditAction('staffTask.update')
  update(@Param('workspaceId') workspaceId: string, @Param('taskId') taskId: string, @Body() dto: UpdateTaskDto) {
    return this.staffTasks.update(workspaceId, taskId, dto);
  }

  /** Any member may call this, but only on their own task — enforced in the service. */
  @Patch(':taskId/status')
  @AuditAction('staffTask.updateStatus')
  updateStatus(
    @Param('workspaceId') workspaceId: string,
    @Param('taskId') taskId: string,
    @CurrentUser() user: AuthenticatedUser,
    @Req() req: TaskRequest,
    @Body() dto: UpdateTaskStatusDto,
  ) {
    return this.staffTasks.updateStatus(workspaceId, user.userId, req.membership!.role, taskId, dto.status);
  }

  @Delete(':taskId')
  @UseGuards(RolesGuard)
  @Roles('OWNER', 'ADMIN')
  @AuditAction('staffTask.delete')
  async remove(@Param('workspaceId') workspaceId: string, @Param('taskId') taskId: string) {
    await this.staffTasks.remove(workspaceId, taskId);
  }
}
