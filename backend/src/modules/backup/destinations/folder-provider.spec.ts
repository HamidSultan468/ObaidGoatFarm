import { mkdtemp, readdir, rm, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { verifyBackupFile } from './base-provider.js';
import { ProviderConfigError, ProviderError } from './provider-errors.js';
import { FolderProvider, SmbShareProvider } from './providers/folder.provider.js';
import { fakeBackupFile, fakeFetch, makeContext } from './provider-test-kit-spec.js';
import { createHash } from 'node:crypto';

let root: string;
let provider: FolderProvider;
const ctxFor = (path: string) => makeContext({ path }, fakeFetch().fn);

beforeAll(async () => {
  root = await mkdtemp(join(tmpdir(), 'chawli-folder-'));
  provider = new FolderProvider([root]);
});
afterAll(async () => rm(root, { recursive: true, force: true }));

describe('Server folder provider (real disk)', () => {
  it('passes a real write / read-back / delete connection test and creates the folder', async () => {
    const result = await provider.testConnection(ctxFor(join(root, 'nested', 'backups')));
    expect(result).toMatchObject({ ok: true, canRead: true, canWrite: true });
    expect(await readdir(join(root, 'nested', 'backups'))).toEqual([]); // the probe file was removed
  });

  it('uploads atomically, lists newest first, downloads identical bytes and deletes', async () => {
    const ctx = ctxFor(join(root, 'set1'));
    const first = fakeBackupFile(300);
    await provider.uploadBackup(ctx, 'old.tsmbak', first);
    await new Promise((r) => setTimeout(r, 20));
    await provider.uploadBackup(ctx, 'new.tsmbak', fakeBackupFile(400));
    await writeFile(join(root, 'set1', 'notes.txt'), 'ignored');
    const list = await provider.listBackups(ctx);
    expect(list.map((b) => b.name)).toEqual(['new.tsmbak', 'old.tsmbak']);
    expect((await provider.downloadBackup(ctx, 'old.tsmbak')).equals(first)).toBe(true);
    await provider.deleteBackup(ctx, 'old.tsmbak');
    expect((await provider.listBackups(ctx)).map((b) => b.name)).toEqual(['new.tsmbak']);
    expect((await readdir(join(root, 'set1'))).some((n) => n.endsWith('.partial'))).toBe(false);
  });

  it('refuses folders outside the allowed roots and ".." tricks', async () => {
    expect(provider.validateConfig({ path: join(root, '..', 'elsewhere') }).errors.path).toBeDefined();
    expect(provider.validateConfig({ path: join(root, 'a', '..', '..', 'x') }).errors.path).toBeDefined();
    expect(provider.validateConfig({ path: join(root, 'ok') }).valid).toBe(true);
    await expect(provider.listBackups(ctxFor(join(tmpdir(), 'not-allowed')))).rejects.toBeInstanceOf(ProviderConfigError);
  });

  it('only ever touches a bare file name inside the folder', async () => {
    const ctx = ctxFor(join(root, 'set2'));
    for (const name of ['../escape.tsmbak', 'a/b.tsmbak', 'a\\b.tsmbak', '..', 'x\u0000.tsmbak']) {
      await expect(provider.uploadBackup(ctx, name, fakeBackupFile()), name).rejects.toBeInstanceOf(ProviderConfigError);
      await expect(provider.downloadBackup(ctx, name), name).rejects.toBeInstanceOf(ProviderConfigError);
    }
  });

  it('a missing backup is a clear not-found, a missing folder lists as empty', async () => {
    await expect(provider.downloadBackup(ctxFor(join(root, 'set3')), 'nope.tsmbak')).rejects.toThrow(/not found/);
    expect(await provider.listBackups(ctxFor(join(root, 'never-created')))).toEqual([]);
  });
});

describe('restore verification (shared by every provider)', () => {
  it('restoreBackup returns the file only when the header and the recorded checksum match', async () => {
    const ctx = ctxFor(join(root, 'set4'));
    const file = fakeBackupFile(500);
    await provider.uploadBackup(ctx, 'b.tsmbak', file);
    const sha = createHash('sha256').update(file).digest('hex');
    expect((await provider.restoreBackup(ctx, 'b.tsmbak', sha)).equals(file)).toBe(true);
    await expect(provider.restoreBackup(ctx, 'b.tsmbak', 'f'.repeat(64))).rejects.toThrow(/checksum/);
    await provider.uploadBackup(ctx, 'junk.tsmbak', Buffer.from('%PDF-1.7 definitely not a backup file at all....'));
    await expect(provider.restoreBackup(ctx, 'junk.tsmbak')).rejects.toBeInstanceOf(ProviderError);
    expect(() => verifyBackupFile(Buffer.from('TSMB'))).toThrow(/not a Chawli/);
  });

  it('testConnection fails clearly when the folder cannot be written', async () => {
    const blocker = join(root, 'a-file');
    await writeFile(blocker, 'x');
    const result = await provider.testConnection(ctxFor(join(blocker, 'inside')));
    expect(result.ok).toBe(false);
    expect(result.message).toMatch(/cannot be/);
  });
});

describe('SMB share provider', () => {
  it('stays unavailable until the administrator lists hosts, and never allows an unlisted host', () => {
    const none = new SmbShareProvider([]);
    expect(none.describe().available).toBe(false);
    expect(none.describe().unavailableReason).toBeTruthy();
    const some = new SmbShareProvider(['nas']);
    expect(some.validateConfig({ host: 'evil', share: 'x' }).errors.host).toMatch(/not allowed/);
    expect(some.validateConfig({ host: 'nas', share: 'backups' }).valid).toBe(true);
    expect(some.validateConfig({ host: 'nas', share: 'backups', folder: '..\\x' }).errors.folder).toBeDefined();
    expect(some.validateConfig({ host: 'nas/../x', share: 'b' }).errors.host).toBeDefined();
  });

  it.runIf(process.platform === 'win32')('builds a UNC path only for an allowed host', async () => {
    const smb = new SmbShareProvider(['nas']);
    await expect(smb.listBackups(makeContext({ host: 'other', share: 's' }, fakeFetch().fn))).rejects.toThrow(/not allowed/);
  });

  it.runIf(process.platform !== 'win32')('explains that a non-Windows server must mount the share', async () => {
    await expect(new SmbShareProvider(['nas']).listBackups(makeContext({ host: 'nas', share: 's' }, fakeFetch().fn))).rejects.toThrow(/Windows server/);
  });
});
