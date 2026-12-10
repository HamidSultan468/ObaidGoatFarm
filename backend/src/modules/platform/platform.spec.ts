import { BadRequestException, ConflictException, ForbiddenException, NotFoundException } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { describe, expect, it, vi } from 'vitest';
import { LICENSE_BLOCKED_MESSAGE, LICENSE_EXPIRED_MESSAGE, WorkspaceGuard } from '../../common/guards/workspace.guard.js';
import { LicensesService, licenseProblem } from './licenses.service.js';
import { maskSecret, PlatformSettingsService } from './platform-settings.service.js';

const DAY = 24 * 60 * 60 * 1000;
const future = new Date(Date.now() + 30 * DAY);
const past = new Date(Date.now() - DAY);

describe('licence state', () => {
  it('blocked or past its expiry closes the workspace; otherwise it is open', () => {
    expect(licenseProblem({ status: 'ACTIVE', expiresAt: future })).toBeNull();
    expect(licenseProblem({ status: 'BLOCKED', expiresAt: future })).toBe('BLOCKED');
    expect(licenseProblem({ status: 'ACTIVE', expiresAt: past })).toBe('EXPIRED');
    expect(licenseProblem(null)).toBeNull();
    expect(licenseProblem(undefined)).toBeNull();
  });
});

describe('WorkspaceGuard and licences', () => {
  const run = async (license: object | null) => {
    const request = { params: { workspaceId: 'w1' }, user: { userId: 'u1' } };
    const prisma = { workspaceMembership: { findUnique: vi.fn().mockResolvedValue({ role: 'OWNER', isActive: true, deniedFeatures: [], workspace: { license } }) } };
    const guard = new WorkspaceGuard(prisma as never, new Reflector());
    const context = { switchToHttp: () => ({ getRequest: () => request }), getHandler: () => () => {}, getClass: () => class {} };
    return guard.canActivate(context as never);
  };

  it('a workspace without a licence, or with a valid one, opens', async () => {
    await expect(run(null)).resolves.toBe(true);
    await expect(run({ status: 'ACTIVE', expiresAt: future })).resolves.toBe(true);
  });

  it('a blocked licence and an expired licence both close it, with their own message', async () => {
    await expect(run({ status: 'BLOCKED', expiresAt: future })).rejects.toThrow(new ForbiddenException(LICENSE_BLOCKED_MESSAGE));
    await expect(run({ status: 'ACTIVE', expiresAt: past })).rejects.toThrow(new ForbiddenException(LICENSE_EXPIRED_MESSAGE));
  });
});

describe('LicensesService', () => {
  const build = () => {
    const prisma = {
      workspace: { findUnique: vi.fn().mockResolvedValue({ id: 'w1', license: null }) },
      clientLicense: {
        create: vi.fn().mockImplementation(({ data }) => Promise.resolve({ id: 'l1', ...data })),
        findUnique: vi.fn().mockResolvedValue({ id: 'l1', clientName: 'Old name' }),
        update: vi.fn().mockImplementation(({ data }) => Promise.resolve({ id: 'l1', status: 'ACTIVE', expiresAt: future, ...data })),
        findMany: vi.fn().mockResolvedValue([{ id: 'l1', status: 'ACTIVE', expiresAt: past }]),
      },
    };
    return { service: new LicensesService(prisma as never), prisma };
  };

  it('creates a client licence for a workspace', async () => {
    const { service, prisma } = build();
    const license = await service.create({ clientName: ' Ahmed Farms ', contactEmail: 'a@b.test', workspaceId: 'w1', expiresAt: future.toISOString() });
    expect(prisma.clientLicense.create.mock.calls[0][0].data).toMatchObject({ clientName: 'Ahmed Farms', workspaceId: 'w1', status: 'ACTIVE' });
    expect(license.problem).toBeNull();
  });

  it('needs a name and an expiry; one licence per workspace; the workspace must exist', async () => {
    const { service, prisma } = build();
    await expect(service.create({ clientName: '  ', expiresAt: future.toISOString() })).rejects.toBeInstanceOf(BadRequestException);
    await expect(service.create({ clientName: 'X' })).rejects.toBeInstanceOf(BadRequestException);
    prisma.workspace.findUnique.mockResolvedValueOnce({ id: 'w1', license: { id: 'other' } });
    await expect(service.create({ clientName: 'X', workspaceId: 'w1', expiresAt: future.toISOString() })).rejects.toBeInstanceOf(ConflictException);
    prisma.workspace.findUnique.mockResolvedValueOnce(null);
    await expect(service.create({ clientName: 'X', workspaceId: 'nope', expiresAt: future.toISOString() })).rejects.toBeInstanceOf(NotFoundException);
  });

  it('blocks, reopens and extends a licence; an expired one is flagged in the list', async () => {
    const { service, prisma } = build();
    expect((await service.update('l1', { status: 'BLOCKED' })).problem).toBe('BLOCKED');
    expect(prisma.clientLicense.update.mock.calls[0][0].data.status).toBe('BLOCKED');
    await service.update('l1', { expiresAt: future.toISOString() });
    expect(prisma.clientLicense.update.mock.calls[1][0].data.expiresAt).toEqual(future);
    expect((await service.list())[0].problem).toBe('EXPIRED');
    prisma.clientLicense.findUnique.mockResolvedValueOnce(null);
    await expect(service.update('missing', {})).rejects.toBeInstanceOf(NotFoundException);
  });
});

describe('PlatformSettingsService', () => {
  const build = () => {
    const rows = new Map<string, { key: string; value: string; isSecret: boolean }>();
    const prisma = {
      platformSetting: {
        findUnique: vi.fn().mockImplementation(({ where }) => Promise.resolve(rows.get(where.key) ?? null)),
        upsert: vi.fn().mockImplementation(({ where, create }) => {
          rows.set(where.key, create);
          return Promise.resolve(create);
        }),
        deleteMany: vi.fn().mockImplementation(({ where }) => {
          rows.delete(where.key);
          return Promise.resolve({});
        }),
      },
    };
    const encryption = { encrypt: (s: string) => `ENC(${s})`, decrypt: (s: string) => s.slice(4, -1) };
    const config = { get: vi.fn().mockReturnValue('v21.0') };
    return { service: new PlatformSettingsService(prisma as never, encryption as never, config as never), rows };
  };
  const KEY = 'sk-ant-abcdefghij1234567890XYZ9';

  it('keeps a secret encrypted and shows it masked, but hands the real key to the AI service', async () => {
    const { service, rows } = build();
    const shown = await service.set('AI_ANTHROPIC_API_KEY', KEY, 'u1');
    expect(rows.get('AI_ANTHROPIC_API_KEY')?.value).toBe(`ENC(${KEY})`);
    expect(shown).toMatchObject({ isSecret: true, isSet: true, shown: maskSecret(KEY) });
    expect(JSON.stringify(await service.describe())).not.toContain(KEY);
    expect(await service.aiDefault()).toEqual({ apiKey: KEY, model: 'claude-sonnet-5-5' });
    await service.set('AI_ANTHROPIC_MODEL', 'claude-opus-5-5', 'u1');
    expect((await service.aiDefault())?.model).toBe('claude-opus-5-5');
  });

  it('rejects unknown settings and wrong values', async () => {
    const { service } = build();
    await expect(service.set('SOMETHING_ELSE', 'x', 'u1')).rejects.toBeInstanceOf(BadRequestException);
    await expect(service.set('APP_THEME', 'pink', 'u1')).rejects.toBeInstanceOf(BadRequestException);
    await expect(service.set('WHATSAPP_GRAPH_VERSION', '21', 'u1')).rejects.toBeInstanceOf(BadRequestException);
    await expect(service.set('AI_ANTHROPIC_API_KEY', 'short', 'u1')).rejects.toBeInstanceOf(BadRequestException);
    await expect(service.clear('SOMETHING_ELSE')).rejects.toBeInstanceOf(BadRequestException);
  });

  it('the WhatsApp version and the app theme come from the settings, with the server default behind them', async () => {
    const { service } = build();
    expect(await service.whatsappGraphBase()).toBe('https://graph.facebook.com/v21.0');
    await service.set('WHATSAPP_GRAPH_VERSION', 'v22.0', 'u1');
    expect(await service.whatsappGraphBase()).toBe('https://graph.facebook.com/v22.0');
    expect(await service.appConfig()).toEqual({ theme: null, forceTheme: false });
    await service.set('APP_THEME', 'walnut', 'u1');
    await service.set('APP_THEME_FORCE', '1', 'u1');
    expect(await service.appConfig()).toEqual({ theme: 'walnut', forceTheme: true });
    await service.clear('APP_THEME');
    expect((await service.appConfig()).theme).toBeNull();
  });

  it('no platform AI key set: no default', async () => {
    expect(await build().service.aiDefault()).toBeNull();
  });
});
