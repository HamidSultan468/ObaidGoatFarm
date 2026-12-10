import { BadRequestException, ForbiddenException } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { describe, expect, it, vi } from 'vitest';
import { WorkspacesService } from '../../modules/workspaces/workspaces.service.js';
import { Feature, NO_PERMISSION_MESSAGE } from '../decorators/feature.decorator.js';
import { isFeatureDenied, WorkspaceGuard } from './workspace.guard.js';

@Feature('LAND')
class LandController {
  list() {}
}

class OpenController {
  list() {}
}

function contextFor(controller: { new (): { list(): void } }, membership: object | null) {
  const request: { params: { workspaceId: string }; user: { userId: string }; membership?: unknown } = { params: { workspaceId: 'w1' }, user: { userId: 'u1' } };
  const prisma = { workspaceMembership: { findUnique: vi.fn().mockResolvedValue(membership) } };
  const guard = new WorkspaceGuard(prisma as never, new Reflector());
  const context = {
    switchToHttp: () => ({ getRequest: () => request }),
    getHandler: () => controller.prototype.list,
    getClass: () => controller,
  };
  return { guard, context: context as never, request };
}

describe('per-member feature permissions (WorkspaceGuard)', () => {
  it('a turned-off feature never opens: "No permission"', async () => {
    const { guard, context } = contextFor(LandController, { role: 'STAFF', isActive: true, deniedFeatures: ['LAND'] });
    await expect(guard.canActivate(context)).rejects.toThrow(new ForbiddenException(NO_PERMISSION_MESSAGE));
  });

  it('owners and admins always keep every feature', async () => {
    for (const role of ['OWNER', 'ADMIN']) {
      const { guard, context } = contextFor(LandController, { role, isActive: true, deniedFeatures: ['LAND'] });
      await expect(guard.canActivate(context)).resolves.toBe(true);
    }
  });

  it('other features and routes without a feature stay open; the switches travel with the request', async () => {
    const land = contextFor(LandController, { role: 'MANAGER', isActive: true, deniedFeatures: ['BACKUP'] });
    await expect(land.guard.canActivate(land.context)).resolves.toBe(true);
    expect(land.request.membership).toEqual({ workspaceId: 'w1', role: 'MANAGER', deniedFeatures: ['BACKUP'] });
    const open = contextFor(OpenController, { role: 'VIEWER', isActive: true, deniedFeatures: ['LAND', 'BACKUP'] });
    await expect(open.guard.canActivate(open.context)).resolves.toBe(true);
  });

  it('no membership is still refused as before', async () => {
    const { guard, context } = contextFor(LandController, null);
    await expect(guard.canActivate(context)).rejects.toBeInstanceOf(ForbiddenException);
  });

  it('isFeatureDenied', () => {
    expect(isFeatureDenied('STAFF', ['REPORTS'], 'REPORTS')).toBe(true);
    expect(isFeatureDenied('STAFF', ['REPORTS'], undefined)).toBe(false);
    expect(isFeatureDenied('ADMIN', ['REPORTS'], 'REPORTS')).toBe(false);
  });
});

describe('WorkspacesService.setMemberPermissions', () => {
  const build = (membership: object) => {
    const prisma = {
      workspaceMembership: {
        findUnique: vi.fn().mockResolvedValue({ id: 'm1', workspaceId: 'w1', isActive: true, ...membership }),
        update: vi.fn().mockImplementation(({ data }) => Promise.resolve({ id: 'm1', ...data })),
      },
    };
    return { service: new WorkspacesService(prisma as never, {} as never), prisma };
  };

  it('saves the turned-off features of a staff member (known ones only)', async () => {
    const { service, prisma } = build({ userId: 'u2', role: 'STAFF' });
    await service.setMemberPermissions('w1', 'm1', ['LAND', 'BACKUP', 'NOPE'], 'u1');
    expect(prisma.workspaceMembership.update.mock.calls[0][0].data).toEqual({ deniedFeatures: ['LAND', 'BACKUP'] });
  });

  it('owners, admins and your own permissions cannot be changed', async () => {
    await expect(build({ userId: 'u2', role: 'ADMIN' }).service.setMemberPermissions('w1', 'm1', ['LAND'], 'u1')).rejects.toBeInstanceOf(BadRequestException);
    await expect(build({ userId: 'u2', role: 'OWNER' }).service.setMemberPermissions('w1', 'm1', ['LAND'], 'u1')).rejects.toBeInstanceOf(BadRequestException);
    await expect(build({ userId: 'u1', role: 'STAFF' }).service.setMemberPermissions('w1', 'm1', ['LAND'], 'u1')).rejects.toBeInstanceOf(BadRequestException);
  });
});
