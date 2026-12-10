import { BadRequestException, ConflictException, ForbiddenException, Injectable, NotFoundException } from '@nestjs/common';
import { APP_FEATURES } from '../../common/decorators/feature.decorator.js';
import { PrismaService } from '../../prisma/prisma.service.js';
import { AccountsService } from '../accounting/accounts/accounts.service.js';
import type { CreateWorkspaceDto } from './dto/create-workspace.dto.js';
import type { InviteMemberDto } from './dto/invite-member.dto.js';
import type { UpdateMemberRoleDto } from './dto/update-member-role.dto.js';
import type { UpdateWorkspaceDto } from './dto/update-workspace.dto.js';

const SLUG_COLLISION_RETRY_LIMIT = 20;

@Injectable()
export class WorkspacesService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly accountsService: AccountsService,
  ) {}

  async create(ownerUserId: string, dto: CreateWorkspaceDto) {
    const slug = await this.resolveUniqueSlug(dto.slug ?? dto.name);

    const workspace = await this.prisma.workspace.create({
      data: {
        name: dto.name,
        slug,
        users: {
          create: { userId: ownerUserId, role: 'OWNER', acceptedAt: new Date() },
        },
      },
    });

    // Every workspace needs somewhere real to post its first transaction —
    // see AccountsService.seedDefaultChartOfAccounts (ACCOUNTING.md).
    await this.accountsService.seedDefaultChartOfAccounts(workspace.id);

    return { ...workspace, myRole: 'OWNER' as const };
  }

  /**
   * The caller's workspaces, each with `myRole` so the client can decide
   * which controls to show. Authorization is still enforced server-side
   * on every route; this field only drives the UI.
   */
  async findAllForUser(userId: string) {
    const workspaces = await this.prisma.workspace.findMany({
      where: { users: { some: { userId, isActive: true } }, isActive: true },
      include: { users: { where: { userId, isActive: true }, select: { role: true, deniedFeatures: true } } },
      orderBy: { createdAt: 'asc' },
    });
    return workspaces.map(({ users, ...workspace }) => ({ ...workspace, myRole: users[0]?.role, myDeniedFeatures: users[0]?.deniedFeatures ?? [] }));
  }

  async findOne(workspaceId: string) {
    const workspace = await this.prisma.workspace.findUnique({ where: { id: workspaceId } });
    if (!workspace || !workspace.isActive) {
      throw new NotFoundException('Workspace not found');
    }
    return workspace;
  }

  /** Renames a workspace — e.g. to reflect the real business name after it was created from a placeholder/test name. */
  async update(workspaceId: string, dto: UpdateWorkspaceDto) {
    return this.prisma.workspace.update({ where: { id: workspaceId }, data: { name: dto.name } });
  }

  async inviteMember(workspaceId: string, dto: InviteMemberDto) {
    const user = await this.prisma.user.findUnique({ where: { email: dto.email } });
    if (!user) {
      throw new NotFoundException('No account exists for that email yet — they must register first');
    }

    const existing = await this.prisma.workspaceMembership.findUnique({
      where: { userId_workspaceId: { userId: user.id, workspaceId } },
    });
    if (existing) {
      throw new ConflictException('This user is already a member of the workspace');
    }

    return this.prisma.workspaceMembership.create({
      data: { userId: user.id, workspaceId, role: dto.role },
    });
  }

  /** Every active member of this workspace — the "Staff" screen's data, and who a role change or removal can target. */
  async listMembers(workspaceId: string) {
    return this.prisma.workspaceMembership.findMany({
      where: { workspaceId, isActive: true },
      orderBy: [{ role: 'asc' }, { invitedAt: 'asc' }],
      select: {
        id: true,
        role: true,
        deniedFeatures: true,
        invitedAt: true,
        acceptedAt: true,
        user: { select: { id: true, email: true, fullName: true, isActive: true, lastLoginAt: true } },
      },
    });
  }

  async setMemberRole(workspaceId: string, membershipId: string, role: UpdateMemberRoleDto['role'], actingUserId: string) {
    const membership = await this.requireMembership(workspaceId, membershipId);
    if (membership.userId === actingUserId) {
      throw new BadRequestException('You cannot change your own role');
    }
    if (membership.role === 'OWNER') {
      throw new ForbiddenException('The workspace owner\'s role cannot be changed here — ownership transfer is a separate operation');
    }
    return this.prisma.workspaceMembership.update({ where: { id: membershipId }, data: { role } });
  }

  /**
   * Per-member feature switches (D079): which features are turned off for a
   * manager, accountant, staff member or viewer. Owners and admins always
   * keep every feature, and nobody changes their own.
   */
  async setMemberPermissions(workspaceId: string, membershipId: string, deniedFeatures: string[], actingUserId: string) {
    const membership = await this.requireMembership(workspaceId, membershipId);
    if (membership.userId === actingUserId) {
      throw new BadRequestException('You cannot change your own permissions');
    }
    if (membership.role === 'OWNER' || membership.role === 'ADMIN') {
      throw new BadRequestException('Owners and admins always have every feature');
    }
    const denied = APP_FEATURES.filter((f) => deniedFeatures.includes(f));
    return this.prisma.workspaceMembership.update({ where: { id: membershipId }, data: { deniedFeatures: denied }, select: { id: true, role: true, deniedFeatures: true } });
  }

  /** Removes a member's access (deactivates the membership — never hard-deleted, so their history on tagged records is preserved). */
  async removeMember(workspaceId: string, membershipId: string, actingUserId: string) {
    const membership = await this.requireMembership(workspaceId, membershipId);
    if (membership.userId === actingUserId) {
      throw new BadRequestException('You cannot remove yourself from the workspace');
    }
    if (membership.role === 'OWNER') {
      throw new ForbiddenException('The workspace owner cannot be removed');
    }
    await this.prisma.workspaceMembership.update({ where: { id: membershipId }, data: { isActive: false } });
  }

  private async requireMembership(workspaceId: string, membershipId: string) {
    const membership = await this.prisma.workspaceMembership.findUnique({ where: { id: membershipId } });
    if (!membership || membership.workspaceId !== workspaceId || !membership.isActive) {
      throw new NotFoundException('Member not found');
    }
    return membership;
  }

  private async resolveUniqueSlug(source: string): Promise<string> {
    const base = this.slugify(source);

    for (let attempt = 0; attempt < SLUG_COLLISION_RETRY_LIMIT; attempt++) {
      const candidate = attempt === 0 ? base : `${base}-${attempt + 1}`;
      const existing = await this.prisma.workspace.findUnique({ where: { slug: candidate } });
      if (!existing) {
        return candidate;
      }
    }

    throw new ForbiddenException('Could not generate a unique workspace identifier — try a different name');
  }

  private slugify(value: string): string {
    const slug = value
      .toLowerCase()
      .trim()
      .replace(/[^a-z0-9]+/g, '-')
      .replace(/^-+|-+$/g, '');

    return slug.length > 0 ? slug.slice(0, 60) : 'workspace';
  }
}
