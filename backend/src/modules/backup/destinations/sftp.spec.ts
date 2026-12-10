import { describe, expect, it } from 'vitest';
import { ProviderAuthError, ProviderUnavailableError } from './provider-errors.js';
import { SftpProvider } from './providers/sftp.provider.js';
import { fakeBackupFile, fakeFetch, makeContext } from './provider-test-kit-spec.js';

/** A stand-in for the optional `ssh2` package: the same call shapes, in memory. */
function fakeSsh2(hostKey: string, password = 'pw') {
  const files = new Map<string, Buffer>();
  class Client {
    private handlers: Record<string, (...a: unknown[]) => void> = {};
    on(event: string, handler: (...a: unknown[]) => void) {
      this.handlers[event] = handler;
      return this;
    }
    connect(options: { password?: string; hostVerifier?: (key: Buffer) => boolean }) {
      queueMicrotask(() => {
        if (options.hostVerifier && !options.hostVerifier(Buffer.from(hostKey))) return this.handlers.error?.(new Error('Host denied (verification failed)'));
        if (options.password !== password) return this.handlers.error?.(new Error('All configured authentication methods failed'));
        this.handlers.ready?.();
      });
    }
    sftp(cb: (e: Error | undefined, s: unknown) => void) {
      cb(undefined, {
        mkdir: (_p: string, done: () => void) => done(),
        writeFile: (p: string, d: Buffer, done: () => void) => (files.set(p, d), done()),
        readFile: (p: string, done: (e: Error | undefined, d: Buffer) => void) => (files.has(p) ? done(undefined, files.get(p)!) : done(new Error('No such file'), Buffer.alloc(0))),
        unlink: (p: string, done: () => void) => (files.delete(p), done()),
        readdir: (dir: string, done: (e: Error | undefined, l: unknown[]) => void) =>
          done(undefined, [...files].filter(([p]) => p.startsWith(`${dir}/`)).map(([p, d]) => ({ filename: p.slice(dir.length + 1), attrs: { size: d.length, mtime: 1_796_897_600, isFile: () => true } }))),
      });
    }
    end() {}
  }
  return { module: { Client }, files };
}

const base = { host: '192.168.1.40', username: 'farm', password: 'pw', remoteDir: '/Chawli' };

describe('SFTP provider', () => {
  it('uploads, lists, downloads and deletes through the SFTP session', async () => {
    const ssh = fakeSsh2('host-key-A');
    const provider = new SftpProvider(async () => ssh.module as never);
    const ctx = makeContext({ ...base }, fakeFetch().fn);
    const file = fakeBackupFile(64);
    await provider.uploadBackup(ctx, 'a.tsmbak', file);
    expect(ssh.files.get('/Chawli/a.tsmbak')?.equals(file)).toBe(true);
    expect((await provider.listBackups(ctx)).map((b) => b.name)).toEqual(['a.tsmbak']);
    expect((await provider.downloadBackup(ctx, 'a.tsmbak')).equals(file)).toBe(true);
    await provider.deleteBackup(ctx, 'a.tsmbak');
    expect(await provider.listBackups(ctx)).toEqual([]);
    expect((await provider.testConnection(ctx)).ok).toBe(true);
  });

  it('remembers the server identity on first use and refuses a changed one', async () => {
    const ctx = makeContext({ ...base }, fakeFetch().fn);
    await new SftpProvider(async () => fakeSsh2('host-key-A').module as never).listBackups(ctx);
    expect(ctx.config.hostKeyFingerprint).toMatch(/^SHA256:/);
    const changed = new SftpProvider(async () => fakeSsh2('host-key-B').module as never);
    await expect(changed.listBackups(ctx)).rejects.toThrow(/identity changed/);
  });

  it('reports a wrong password as a login problem', async () => {
    const provider = new SftpProvider(async () => fakeSsh2('k', 'other').module as never);
    await expect(provider.listBackups(makeContext({ ...base }, fakeFetch().fn))).rejects.toBeInstanceOf(ProviderAuthError);
  });

  it('tells the administrator what to install when the optional ssh2 package is missing', async () => {
    const provider = new SftpProvider();
    const result = await provider.testConnection(makeContext({ ...base }, fakeFetch().fn));
    expect(result.ok).toBe(false);
    expect(result.message).toMatch(/npm install ssh2/);
    await expect(provider.listBackups(makeContext({ ...base }, fakeFetch().fn))).rejects.toBeInstanceOf(ProviderUnavailableError);
  });

  it('validates settings and rejects path tricks', () => {
    const provider = new SftpProvider();
    expect(provider.validateConfig({ ...base, remoteDir: '/a/../b' }).errors.remoteDir).toBeDefined();
    expect(provider.validateConfig({ ...base, port: '70000' }).errors.port).toBeDefined();
    expect(provider.validateConfig(base).valid).toBe(true);
  });
});
