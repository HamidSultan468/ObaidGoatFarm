import { BadRequestException, ForbiddenException, Injectable, NotFoundException } from '@nestjs/common';
import type { TaskStatus, WorkspaceRole } from '@prisma/client';
import { PrismaService } from '../../prisma/prisma.service.js';
import { NotificationsService } from '../notifications/notifications.service.js';
import type { CreateTaskDto } from './dto/create-task.dto.js';
import type { ListTasksQueryDto } from './dto/list-tasks-query.dto.js';
import type { UpdateTaskDto } from './dto/update-task.dto.js';
import { NOTIFICATION_TEMPLATES } from '../notifications/notification-templates.js';

const TASK_SELECT = {
  id: true,
  title: true,
  description: true,
  priority: true,
  module: true,
  dueAt: true,
  status: true,
  completedAt: true,
  createdAt: true,
  updatedAt: true,
  assignedTo: { select: { id: true, fullName: true, email: true } },
  assignedBy: { select: { id: true, fullName: true, email: true } },
} as const;

/** Forward-only, per the request's own spec: Pending -> In Progress -> Done. */
const ALLOWED_TRANSITIONS: Record<TaskStatus, TaskStatus[]> = {
  PENDING: ['IN_PROGRESS', 'DONE'],
  IN_PROGRESS: ['DONE'],
  DONE: [],
};

/** OWNER/ADMIN may see and manage every task; these roles may see every task read-only too. */
const TASK_FULL_VISIBILITY: WorkspaceRole[] = ['OWNER', 'ADMIN', 'MANAGER', 'ACCOUNTANT'];

@Injectable()
export class StaffTasksService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly notifications: NotificationsService,
  ) {}

  async create(workspaceId: string, assignedByUserId: string, dto: CreateTaskDto) {
    await this.requireActiveMember(workspaceId, dto.assignedToUserId);
    const task = await this.prisma.staffTask.create({
      data: {
        workspaceId,
        title: dto.title,
        description: dto.description,
        assignedToUserId: dto.assignedToUserId,
        assignedByUserId,
        priority: dto.priority,
        module: dto.module,
        dueAt: new Date(dto.dueAt),
      },
      select: TASK_SELECT,
    });
    await this.notifications.notifyUsers([dto.assignedToUserId], {
      workspaceId,
      category: 'STAFF_TASK',
      title: `New task assigned: ${task.title}`,
      body: `Due ${task.dueAt.toISOString().slice(0, 10)} — ${task.priority.toLowerCase()} priority.`,
      template: {
        key: NOTIFICATION_TEMPLATES.taskAssigned,
        params: { task: task.title, date: task.dueAt.toISOString().slice(0, 10), priority: task.priority },
      },
      createdByUserId: assignedByUserId,
    });
    return task;
  }

  /** STAFF/VIEWER see only their own tasks; everyone else sees every task in the workspace. */
  async findAll(workspaceId: string, callerUserId: string, callerRole: WorkspaceRole, query: ListTasksQueryDto) {
    const scopedToSelf = !TASK_FULL_VISIBILITY.includes(callerRole);
    const now = new Date();
    const statusFilter =
      query.status === 'OVERDUE'
        ? { status: { not: 'DONE' as const }, dueAt: { lt: now } }
        : query.status
          ? { status: query.status }
          : {};

    const tasks = await this.prisma.staffTask.findMany({
      where: {
        workspaceId,
        ...(scopedToSelf ? { assignedToUserId: callerUserId } : {}),
        ...statusFilter,
        ...(query.search
          ? {
              OR: [
                { title: { contains: query.search, mode: 'insensitive' } },
                { assignedTo: { fullName: { contains: query.search, mode: 'insensitive' } } },
              ],
            }
          : {}),
      },
      orderBy: { dueAt: 'asc' },
      select: TASK_SELECT,
    });
    return tasks;
  }

  async findOne(workspaceId: string, callerUserId: string, callerRole: WorkspaceRole, taskId: string) {
    const task = await this.requireTask(workspaceId, taskId);
    if (!TASK_FULL_VISIBILITY.includes(callerRole) && task.assignedTo.id !== callerUserId) {
      throw new ForbiddenException('You may only view your own tasks');
    }
    return task;
  }

  /** OWNER/ADMIN: edit any field, including reassigning or forcing the status. */
  async update(workspaceId: string, taskId: string, dto: UpdateTaskDto) {
    await this.requireTaskRow(workspaceId, taskId);
    if (dto.assignedToUserId) {
      await this.requireActiveMember(workspaceId, dto.assignedToUserId);
    }
    return this.prisma.staffTask.update({
      where: { id: taskId },
      data: {
        title: dto.title,
        description: dto.description,
        assignedToUserId: dto.assignedToUserId,
        priority: dto.priority,
        module: dto.module,
        dueAt: dto.dueAt ? new Date(dto.dueAt) : undefined,
        status: dto.status,
        completedAt: dto.status === 'DONE' ? new Date() : dto.status ? null : undefined,
      },
      select: TASK_SELECT,
    });
  }

  /** The assignee's own status control — forward-only. VIEWER/ACCOUNTANT are view-only and may never use this, even on their own task. */
  async updateStatus(workspaceId: string, callerUserId: string, callerRole: WorkspaceRole, taskId: string, status: TaskStatus) {
    if (callerRole === 'VIEWER' || callerRole === 'ACCOUNTANT') {
      throw new ForbiddenException('This role is view-only and cannot update task status');
    }
    const task = await this.requireTaskRow(workspaceId, taskId);
    if (task.assignedToUserId !== callerUserId) {
      throw new ForbiddenException('You may only update the status of your own tasks');
    }
    if (!ALLOWED_TRANSITIONS[task.status].includes(status)) {
      throw new BadRequestException(`A task in ${task.status} status cannot move to ${status}`);
    }
    const updated = await this.prisma.staffTask.update({
      where: { id: taskId },
      data: { status, completedAt: status === 'DONE' ? new Date() : undefined },
      select: TASK_SELECT,
    });
    if (status === 'DONE') {
      await this.notifications.notifyRoles(workspaceId, ['OWNER', 'ADMIN'], {
        workspaceId,
        category: 'STAFF_TASK',
        title: `Task done by ${updated.assignedTo.fullName}`,
        body: updated.title,
        template: { key: NOTIFICATION_TEMPLATES.taskDone, params: { assignee: updated.assignedTo.fullName, task: updated.title } },
        createdByUserId: callerUserId,
      });
    }
    return updated;
  }

  async remove(workspaceId: string, taskId: string) {
    await this.requireTaskRow(workspaceId, taskId);
    await this.prisma.staffTask.delete({ where: { id: taskId } });
  }

  private async requireTaskRow(workspaceId: string, taskId: string) {
    const task = await this.prisma.staffTask.findFirst({ where: { id: taskId, workspaceId } });
    if (!task) throw new NotFoundException('Task not found');
    return task;
  }

  private async requireTask(workspaceId: string, taskId: string) {
    const task = await this.prisma.staffTask.findFirst({ where: { id: taskId, workspaceId }, select: TASK_SELECT });
    if (!task) throw new NotFoundException('Task not found');
    return task;
  }

  private async requireActiveMember(workspaceId: string, userId: string) {
    const membership = await this.prisma.workspaceMembership.findUnique({
      where: { userId_workspaceId: { userId, workspaceId } },
    });
    if (!membership || !membership.isActive) {
      throw new BadRequestException('A task can only be assigned to an active member of this workspace');
    }
  }
}
