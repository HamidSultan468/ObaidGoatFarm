import {
  ForbiddenException,
  Injectable,
  type CanActivate,
  type ExecutionContext,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import type { Request } from 'express';
import { PrismaService } from '../../prisma/prisma.service.js';
import type { AuthenticatedUser } from '../decorators/current-user.decorator.js';
import { FEATURE_KEY, NO_PERMISSION_MESSAGE, type AppFeature } from '../decorators/feature.decorator.js';
import type { WorkspaceRole } from '@prisma/client';
import { licenseProblem } from '../../modules/platform/licenses.service.js';

export const LICENSE_BLOCKED_MESSAGE = 'This workspace is blocked. Contact your provider.';
export const LICENSE_EXPIRED_MESSAGE = 'This workspace licence has expired. Contact your provider.';

export interface WorkspaceMembershipContext {
  workspaceId: string;
  role: WorkspaceRole;
  /** Features turned off for this member (D079). */
  deniedFeatures: string[];
}

/** Owners and admins always have every feature; per-member switches apply to everyone else. */
export function isFeatureDenied(role: WorkspaceRole, deniedFeatures: readonly string[], feature: AppFeature | undefined): boolean {
  if (!feature || role === 'OWNER' || role === 'ADMIN') return false;
  return deniedFeatures.includes(feature);
}

/**
 * Enforces tenant isolation (CLAUDE.md §4, DECISIONS.md D005): resolves the
 * caller's membership for the :workspaceId in the route and rejects the
 * request if none exists. Never trusts a client-supplied workspace claim —
 * membership is re-checked against the database on every request.
 */
@Injectable()
export class WorkspaceGuard implements CanActivate {
  constructor(
    private readonly prisma: PrismaService,
    private readonly reflector: Reflector,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context
      .switchToHttp()
      .getRequest<Request & { user: AuthenticatedUser; membership?: WorkspaceMembershipContext }>();

    const workspaceId = request.params.workspaceId;
    if (!workspaceId || Array.isArray(workspaceId)) {
      throw new ForbiddenException('No workspace specified for this request');
    }

    const membership = await this.prisma.workspaceMembership.findUnique({
      where: { userId_workspaceId: { userId: request.user.userId, workspaceId } },
      include: { workspace: { select: { license: { select: { status: true, expiresAt: true } } } } },
    });

    if (!membership || !membership.isActive) {
      throw new ForbiddenException('You do not have access to this workspace');
    }

    // A blocked or expired licence (D082) closes the workspace for every member.
    const problem = licenseProblem(membership.workspace?.license);
    if (problem) throw new ForbiddenException(problem === 'BLOCKED' ? LICENSE_BLOCKED_MESSAGE : LICENSE_EXPIRED_MESSAGE);

    const deniedFeatures = membership.deniedFeatures ?? [];
    // Per-member feature switches (D079): a turned-off feature never opens, whatever the role allows.
    const feature = this.reflector.getAllAndOverride<AppFeature | undefined>(FEATURE_KEY, [context.getHandler(), context.getClass()]);
    if (isFeatureDenied(membership.role, deniedFeatures, feature)) {
      throw new ForbiddenException(NO_PERMISSION_MESSAGE);
    }

    request.membership = { workspaceId, role: membership.role, deniedFeatures };
    return true;
  }
}
