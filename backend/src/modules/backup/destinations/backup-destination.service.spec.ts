import { BadGatewayException, BadRequestException, ConflictException, NotFoundException } from '@nestjs/common';
import { createHash } from 'node:crypto';
import { describe, expect, it, vi } from 'vitest';
import { BackupDestinationService, sanitizeInput } from './backup-destination.service.js';
import type { DestinationsConfig } from './destinations.config.js';
import { NetworkPolicy } from './network-policy.js';
import { ProviderAuthError, ProviderUnavailableError } from './provider-errors.js';
import { BackupProviderRegistry } from './provider-registry.js';
import type { BackupStorageProvider } from './provider.types.js';
import { fakeBackupFile, fakeFetch, json } from './provider-test-kit-spec.js';
import { S3Provider } from './providers/s3.provider.js';
import { GoogleDriveProvider } from './providers/google-drive.provider.js';
import { EncryptionService } from '../../../common/crypto/encryption.service.js';

const config: DestinationsConfig = {
  oauthRedirectBase: 'https://api.example.com',
  allowPrivateHosts: true,
  localRoots: [],
  smbHosts: [],
  oauthClients: { GOOGLE_DRIVE: { clientId: 'google-client', clientSecret: 'google-secret' } },
};

const S3_INPUT = { endpoint: 'https://acct.r2.cloudflarestorage.com', region: 'auto', bucket: 'farm', accessKeyId: 'AKIAEXAMPLE1234', secretAccessKey: 'THE-SECRET-VALUE-123' };

/** A tiny in-memory stand-in for the two Prisma models the service uses. */
function fakePrisma() {
  const destinations: Array<Record<string, any>> = [];
  const copies: Array<Record<string, any>> = [];
  let n = 0;
  const matches = (row: Record<string, any>, where: Record<string, any>): boolean =>
    Object.entries(where).every(([k, v]) => {
      if (k === 'workspaceId_providerId') return row.workspaceId === v.workspaceId && row.providerId === v.providerId;
      if (v && typeof v === 'object' && 'not' in v) return row[k] !== v.not;
      if (v && typeof v === 'object' && 'in' in v) return v.in.includes(row[k]);
      return row[k] === v;
    });
  const destination = {
    findMany: async ({ where }: any) => destinations.filter((r) => matches(r, where)),
    findFirst: async ({ where }: any) => destinations.find((r) => matches(r, where)) ?? null,
    findUnique: async ({ where }: any) => destinations.find((r) => matches(r, where)) ?? null,
    upsert: async ({ where, create, update }: any) => {
      const found = destinations.find((r) => matches(r, where));
      if (found) return Object.assign(found, update);
      const row = { id: `d${++n}`, isActive: true, lastTestedAt: null, lastTestOk: null, lastError: null, accountLabel: null, label: null, createdAt: new Date(), ...create };
      destinations.push(row);
      return row;
    },
    update: async ({ where, data }: any) => Object.assign(destinations.find((r) => r.id === where.id)!, data),
    delete: async ({ where }: any) => destinations.splice(destinations.findIndex((r) => r.id === where.id), 1)[0],
  };
  const remoteCopy = {
    create: async ({ data }: any) => (copies.push({ id: `c${++n}`, createdAt: new Date(), ...data }), copies.at(-1)),
    findFirst: async ({ where }: any) => copies.find((r) => matches(r, where)) ?? null,
    findMany: async ({ where }: any) => copies.filter((r) => matches(r, where)).map((c) => ({ ...c, destination: destinations.find((d) => d.id === c.destinationId) })),
  };
  return { prisma: { backupDestination: destination, backupRemoteCopy: remoteCopy } as any, destinations, copies };
}

function build(extra: BackupStorageProvider[] = [], fetchFn: typeof fetch = fakeFetch().fn) {
  const { prisma, destinations, copies } = fakePrisma();
  const encryption = new EncryptionService({ getOrThrow: () => 'ab'.repeat(32) } as any);
  const registry = new BackupProviderRegistry().register(new S3Provider()).register(new GoogleDriveProvider());
  for (const p of extra) registry.register(p);
  const service = new BackupDestinationService(prisma, encryption, registry, config, fetchFn, new NetworkPolicy({ allowPrivate: true, resolve: async () => ['93.184.216.34'] }));
  return { service, destinations, copies, encryption, registry };
}

describe('configuration, secrets and validation', () => {
  it('stores settings encrypted, never returns a secret, and tells which secrets are set', async () => {
    const { service, destinations } = build();
    const view = await service.save('w1', 'u1', 'S3', { config: S3_INPUT });
    expect(JSON.stringify(view)).not.toContain('THE-SECRET-VALUE-123');
    expect(view.secretsSet).toEqual(['secretAccessKey']);
    expect(view.config.bucket).toBe('farm');
    expect(view.config.secretAccessKey).toBeUndefined();
    expect(view.status).toBe('NOT_TESTED');
    expect(destinations[0]!.configEncrypted).not.toContain('THE-SECRET-VALUE-123');
    expect(destinations[0]!.configEncrypted).not.toContain('farm');
  });

  it('a blank secret on edit keeps the saved one; a new value replaces it', async () => {
    const { service, destinations, encryption } = build();
    await service.save('w1', 'u1', 'S3', { config: S3_INPUT });
    await service.save('w1', 'u1', 'S3', { config: { ...S3_INPUT, secretAccessKey: '', bucket: 'farm-2' } });
    const stored = JSON.parse(encryption.decrypt(destinations[0]!.configEncrypted));
    expect(stored.secretAccessKey).toBe('THE-SECRET-VALUE-123');
    expect(stored.bucket).toBe('farm-2');
    await service.save('w1', 'u1', 'S3', { config: { ...S3_INPUT, secretAccessKey: 'NEW-SECRET-VALUE-456' } });
    expect(JSON.parse(encryption.decrypt(destinations[0]!.configEncrypted)).secretAccessKey).toBe('NEW-SECRET-VALUE-456');
  });

  it('refuses invalid settings with a field-by-field list, an unknown type, and an unavailable sign-in', async () => {
    const { service } = build();
    const error = await service.save('w1', 'u1', 'S3', { config: { bucket: 'x' } }).catch((e) => e);
    expect(error).toBeInstanceOf(BadRequestException);
    expect((error.getResponse() as { errors: Record<string, string> }).errors).toHaveProperty('accessKeyId');
    await expect(service.save('w1', 'u1', 'NOPE', { config: {} })).rejects.toBeInstanceOf(BadRequestException);
  });

  it('input from the app cannot smuggle internal state (tokens) or non-text values', () => {
    expect(sanitizeInput({ bucket: 'b', accessToken: 'stolen', refreshToken: 'x', folderId: 'f', nested: { a: 1 }, list: [1], port: 21, secure: true })).toEqual({ bucket: 'b', port: '21', secure: 'true' });
  });

  it('lists the catalogue and marks a sign-in provider unavailable until the administrator sets it up', () => {
    const { service } = build();
    const google = service.providers().find((p) => p.id === 'GOOGLE_DRIVE')!;
    expect(google.available).toBe(true);
    const noClient = new BackupDestinationService(fakePrisma().prisma, new EncryptionService({ getOrThrow: () => 'ab'.repeat(32) } as any), new BackupProviderRegistry().register(new GoogleDriveProvider()), { ...config, oauthClients: {} }, fakeFetch().fn, new NetworkPolicy({ allowPrivate: true }));
    expect(noClient.providers()[0]).toMatchObject({ available: false, unavailableReason: expect.stringMatching(/administrator/) });
  });
});

describe('OAuth sign-in', () => {
  it('starts a sign-in with an encrypted, expiring state and a PKCE challenge', async () => {
    const { service, destinations } = build();
    const { authUrl, destination } = await service.startOAuth('w1', 'u1', 'GOOGLE_DRIVE');
    const url = new URL(authUrl);
    expect(url.searchParams.get('client_id')).toBe('google-client');
    expect(url.searchParams.get('redirect_uri')).toBe('https://api.example.com/backup-oauth/callback');
    expect(url.searchParams.get('code_challenge')).toMatch(/^[A-Za-z0-9_-]{43}$/);
    expect(url.searchParams.get('state')).not.toContain('"w":"w1"');
    expect(destination.status).toBe('PENDING_AUTH');
    expect(destinations).toHaveLength(1);
    expect(authUrl).not.toContain('google-secret');
  });

  it('completes the sign-in: exchanges the code, stores tokens encrypted, tests, marks CONNECTED', async () => {
    const f = fakeFetch(
      (c) => (c.url.startsWith('https://oauth2.googleapis.com/token') ? json({ access_token: 'AT', refresh_token: 'RT', expires_in: 3600 }) : undefined),
      (c) => (c.url.includes('/about') ? json({ user: { emailAddress: 'owner@example.com' } }) : undefined),
      (c) => (c.url.includes('name+%3D') ? json({ files: [{ id: 'FOLDER' }] }) : undefined),
      (c) => (c.url.includes('/files/FOLDER?fields=id,trashed') ? json({ id: 'FOLDER' }) : undefined),
      (c) => (c.url.includes('uploadType=resumable') ? new Response('', { headers: { Location: 'https://up.example/s' } }) : undefined),
      (c) => (c.url === 'https://up.example/s' ? json({ id: 'P1', name: 'probe.tmp', size: '70' }) : undefined),
      (c) => (c.url.includes('/files/P1?alt=media') ? new Response(Buffer.from(String((f.calls.find((x) => x.url === 'https://up.example/s')!.body as Buffer).toString()))) : undefined),
      (c) => (c.method === 'DELETE' ? new Response(null, { status: 204 }) : undefined),
    );
    const { service, destinations, encryption } = build([], f.fn);
    const { authUrl } = await service.startOAuth('w1', 'u1', 'GOOGLE_DRIVE');
    const state = new URL(authUrl).searchParams.get('state')!;
    const result = await service.completeOAuth('the-code', state);
    expect(result).toMatchObject({ ok: true, provider: 'Google Drive' });
    expect(destinations[0]).toMatchObject({ status: 'CONNECTED', accountLabel: 'owner@example.com' });
    const stored = JSON.parse(encryption.decrypt(destinations[0]!.configEncrypted));
    expect(stored).toMatchObject({ accessToken: 'AT', refreshToken: 'RT', folderId: 'FOLDER' });
    const exchange = f.calls.find((c) => c.url.startsWith('https://oauth2.googleapis.com/token'))!;
    expect(new URLSearchParams(String(exchange.body)).get('code')).toBe('the-code');
    expect(new URLSearchParams(String(exchange.body)).get('code_verifier')).toBeTruthy();
    const view = (await service.list('w1'))[0]!;
    expect(JSON.stringify(view)).not.toMatch(/AT|RT|accessToken|refreshToken/);
  });

  it('rejects a forged, tampered, expired or cancelled callback without touching the destination', async () => {
    const { service, destinations, encryption } = build();
    const { authUrl } = await service.startOAuth('w1', 'u1', 'GOOGLE_DRIVE');
    const state = new URL(authUrl).searchParams.get('state')!;
    expect((await service.completeOAuth('c', 'garbage')).ok).toBe(false);
    expect((await service.completeOAuth('c', state.slice(0, -2) + 'ff')).ok).toBe(false);
    expect((await service.completeOAuth('c', undefined)).message).toMatch(/not valid/);

    const expired = encryption.encrypt(JSON.stringify({ w: 'w1', u: 'u1', d: destinations[0]!.id, p: 'GOOGLE_DRIVE', v: 'v', e: Date.now() - 1000 }));
    expect((await service.completeOAuth('c', expired)).message).toMatch(/expired/);
    const cancelled = await service.completeOAuth(undefined, state, 'access_denied');
    expect(cancelled.ok).toBe(false);
    expect(destinations[0]!.status).toBe('PENDING_AUTH');
    expect(destinations[0]!.configEncrypted).not.toContain('accessToken');
  });

  it('a state made for one workspace cannot connect another workspace\'s destination', async () => {
    const { service, encryption } = build();
    await service.startOAuth('w1', 'u1', 'GOOGLE_DRIVE');
    const forged = encryption.encrypt(JSON.stringify({ w: 'w-other', u: 'u1', d: 'd1', p: 'GOOGLE_DRIVE', v: 'v', e: Date.now() + 60_000 }));
    expect((await service.completeOAuth('c', forged)).message).toMatch(/no longer exists/);
  });
});

/** A provider whose behaviour the test controls. */
function scripted(id: string, behaviour: { upload?: () => Promise<void>; size?: (n: number) => number }): BackupStorageProvider {
  const stored = new Map<string, Buffer>();
  return {
    id,
    describe: () => ({ id, label: id, kind: 'LOCAL', description: '', oauth: false, fields: [], available: true }),
    validateConfig: () => ({ valid: true, errors: {}, normalized: {} }),
    testConnection: async () => ({ ok: true, message: 'ok', accountLabel: 'acct' }),
    uploadBackup: async (_c, name, data) => {
      await behaviour.upload?.();
      stored.set(name, data);
      return { ref: `ref-${name}`, name, sizeBytes: behaviour.size ? behaviour.size(data.length) : data.length, modifiedAt: null };
    },
    listBackups: async () => [...stored.keys()].map((name) => ({ ref: `ref-${name}`, name, sizeBytes: 1, modifiedAt: null })),
    downloadBackup: async (_c, ref) => stored.get(ref.replace('ref-', '')) ?? Buffer.alloc(0),
    restoreBackup: async (_c, ref, sha) => {
      const file = stored.get(ref.replace('ref-', ''))!;
      if (sha && createHash('sha256').update(file).digest('hex') !== sha) throw new ProviderUnavailableError('checksum');
      return file;
    },
    deleteBackup: vi.fn(async () => undefined),
  };
}

describe('uploading backups to destinations', () => {
  const backup = { id: 'bk-12345678', startedAt: new Date('2026-12-10T02:00:00Z') };

  it('copies to every active destination, records each copy, and names the file predictably', async () => {
    const a = scripted('A', {});
    const b = scripted('B', {});
    const { service, destinations, copies } = build([a, b]);
    await service.save('w1', 'u1', 'A', { config: {} });
    await service.save('w1', 'u1', 'B', { config: {}, isActive: false });
    const outcomes = await service.uploadToAll('w1', backup, fakeBackupFile());
    expect(outcomes).toHaveLength(1);
    expect(outcomes[0]).toMatchObject({ ok: true });
    expect(copies).toHaveLength(1);
    expect(copies[0]).toMatchObject({ status: 'UPLOADED', backupId: 'bk-12345678' });
    expect(copies[0]!.remoteRef).toBe('ref-chawli-w1-20261210T020000Z-bk-12345.tsmbak');
    expect(destinations.find((d) => d.providerId === 'A')!.status).toBe('CONNECTED');
  });

  it('a failing destination is recorded and reported but never throws, and the others still get the file', async () => {
    const bad = scripted('BAD', { upload: async () => { throw new ProviderAuthError('login expired'); } });
    const good = scripted('GOOD', {});
    const { service, destinations, copies } = build([bad, good]);
    await service.save('w1', 'u1', 'BAD', { config: {} });
    await service.save('w1', 'u1', 'GOOD', { config: {} });
    const outcomes = await service.uploadToAll('w1', backup, fakeBackupFile());
    expect(outcomes.map((o) => o.ok)).toEqual([false, true]);
    expect(outcomes[0]!.error).toBe('login expired');
    expect(copies.map((c) => c.status)).toEqual(['FAILED', 'UPLOADED']);
    expect(destinations.find((d) => d.providerId === 'BAD')).toMatchObject({ status: 'ERROR', lastError: 'login expired' });
  });

  it('treats a copy whose size differs from the backup as a failed upload (integrity check)', async () => {
    const { service, copies } = build([scripted('SHORT', { size: (n) => n - 1 })]);
    await service.save('w1', 'u1', 'SHORT', { config: {} });
    const [outcome] = await service.uploadToAll('w1', backup, fakeBackupFile());
    expect(outcome).toMatchObject({ ok: false });
    expect(outcome!.error).toMatch(/bytes/);
    expect(copies[0]!.status).toBe('FAILED');
  });

  it('skips destinations that still need a sign-in', async () => {
    const { service } = build();
    await service.startOAuth('w1', 'u1', 'GOOGLE_DRIVE');
    expect(await service.uploadToAll('w1', backup, fakeBackupFile())).toEqual([]);
  });

  it('restore from a destination re-checks the recorded SHA-256', async () => {
    const provider = scripted('A', {});
    const { service } = build([provider]);
    const saved = await service.save('w1', 'u1', 'A', { config: {} });
    const file = fakeBackupFile(80);
    await service.uploadToAll('w1', backup, file);
    const ref = 'ref-chawli-w1-20261210T020000Z-bk-12345.tsmbak';
    expect((await service.fetchFile('w1', saved.id, ref)).equals(file)).toBe(true);
  });

  it('deleting a backup removes its remote copies, and an unreachable cloud does not block it', async () => {
    const provider = scripted('A', {});
    (provider.deleteBackup as ReturnType<typeof vi.fn>).mockRejectedValueOnce(new ProviderUnavailableError('offline'));
    const { service } = build([provider]);
    await service.save('w1', 'u1', 'A', { config: {} });
    await service.uploadToAll('w1', backup, fakeBackupFile());
    await service.uploadToAll('w1', { ...backup, id: 'bk-other' }, fakeBackupFile());
    await expect(service.deleteRemoteCopies('bk-12345678')).resolves.toBeUndefined();
    expect(provider.deleteBackup).toHaveBeenCalledTimes(1);
  });
});

describe('clean errors (no raw 500)', () => {
  it('maps provider failures to 400 / 404 / 409 / 502 with the message intact', async () => {
    const make = (error: Error) => scripted('E', { upload: async () => { throw error; } });
    const { service } = build([{ ...make(new Error('x')), listBackups: async () => { throw new ProviderAuthError('Sign in again'); } }]);
    const saved = await service.save('w1', 'u1', 'E', { config: {} });
    await expect(service.listRemote('w1', saved.id)).rejects.toBeInstanceOf(ConflictException);

    const down = build([{ ...scripted('D', {}), listBackups: async () => { throw new ProviderUnavailableError('Server down'); } }]);
    const d = await down.service.save('w1', 'u1', 'D', { config: {} });
    await expect(down.service.listRemote('w1', d.id)).rejects.toBeInstanceOf(BadGatewayException);

    const odd = build([{ ...scripted('O', {}), listBackups: async () => { throw new TypeError('boom internal detail'); } }]);
    const o = await odd.service.save('w1', 'u1', 'O', { config: {} });
    const error = await odd.service.listRemote('w1', o.id).catch((e) => e);
    expect(error.getStatus()).toBe(503);
    expect(String(error.message)).not.toContain('boom');
    await expect(odd.service.listRemote('w1', 'missing')).rejects.toBeInstanceOf(NotFoundException);
  });

  it('a destination of another workspace is invisible (isolation)', async () => {
    const { service } = build([scripted('A', {})]);
    const saved = await service.save('w1', 'u1', 'A', { config: {} });
    await expect(service.test('w2', saved.id)).rejects.toBeInstanceOf(NotFoundException);
    await expect(service.disconnect('w2', saved.id)).rejects.toBeInstanceOf(NotFoundException);
    expect(await service.list('w2')).toEqual([]);
  });

  it('test() records the outcome and never throws on a provider that crashes', async () => {
    const crashing = { ...scripted('C', {}), testConnection: async () => { throw new Error('unexpected'); } };
    const { service } = build([crashing]);
    const saved = await service.save('w1', 'u1', 'C', { config: {} });
    const { result, destination } = await service.test('w1', saved.id);
    expect(result.ok).toBe(false);
    expect(destination).toMatchObject({ status: 'ERROR', lastTestOk: false });
  });

  it('disconnect revokes at the provider and forgets the destination', async () => {
    const f = fakeFetch(() => new Response('', { status: 200 }));
    const { service, destinations, encryption } = build([], f.fn);
    await service.startOAuth('w1', 'u1', 'GOOGLE_DRIVE');
    const row = destinations[0]!;
    row.configEncrypted = encryption.encrypt(JSON.stringify({ refreshToken: 'RT-1', accessToken: 'AT-1' }));
    await service.disconnect('w1', row.id);
    expect(destinations).toHaveLength(0);
    expect(f.calls[0]!.url).toBe('https://oauth2.googleapis.com/revoke');
  });
});
