import { createServer, type Server, type Socket } from 'node:net';
import { afterEach, describe, expect, it } from 'vitest';
import { ProviderAuthError, ProviderConfigError } from './provider-errors.js';
import { FtpProvider } from './providers/ftp.provider.js';
import { fakeBackupFile, fakeFetch, makeContext } from './provider-test-kit-spec.js';

/** A small in-process FTP server (passive mode) so the real client code is exercised end to end. */
function startFtpServer(options: { mlsd?: boolean } = {}) {
  const files = new Map<string, Buffer>();
  const dirs = new Set<string>(['/']);
  const log: string[] = [];
  const dataServers: Server[] = [];
  const server = createServer((sock: Socket) => {
    let cwd = '/';
    let user = '';
    let dataSocket: Promise<Socket> | null = null;
    const send = (line: string): void => void sock.write(`${line}\r\n`);
    const path = (name: string) => `${cwd.replace(/\/$/, '')}/${name}`;
    send('220 fake ftp ready');
    let buffer = '';
    let queue = Promise.resolve();
    sock.on('data', (chunk) => {
      buffer += chunk.toString();
      let i: number;
      while ((i = buffer.indexOf('\r\n')) >= 0) {
        const line = buffer.slice(0, i);
        buffer = buffer.slice(i + 2);
        queue = queue.then(() => handle(line));
      }
    });
    sock.on('error', () => undefined);

    async function handle(line: string) {
      const space = line.indexOf(' ');
      const cmd = (space < 0 ? line : line.slice(0, space)).toUpperCase();
      const arg = space < 0 ? '' : line.slice(space + 1);
      log.push(cmd === 'PASS' ? 'PASS ***' : line);
      switch (cmd) {
        case 'AUTH': return send('502 TLS not supported');
        case 'USER': user = arg; return send('331 password please');
        case 'PASS': return arg === 'pw' && user === 'farm' ? send('230 welcome') : send('530 login incorrect');
        case 'TYPE': return send('200 binary');
        case 'MKD': if (dirs.has(arg)) return send('550 exists'); dirs.add(arg); return send(`257 "${arg}" created`);
        case 'CWD': if (!dirs.has(arg)) return send('550 no such folder'); cwd = arg; return send('250 ok');
        case 'EPSV': {
          const ds = createServer();
          dataServers.push(ds);
          dataSocket = new Promise<Socket>((resolve) => ds.once('connection', resolve));
          await new Promise<void>((resolve) => ds.listen(0, '127.0.0.1', resolve));
          return send(`229 Entering Extended Passive Mode (|||${(ds.address() as { port: number }).port}|)`);
        }
        case 'STOR': {
          send('150 go ahead');
          const ds = await dataSocket!;
          const chunks: Buffer[] = [];
          await new Promise<void>((resolve) => { ds.on('data', (c) => chunks.push(c)); ds.on('end', resolve); ds.on('close', resolve); });
          files.set(path(arg), Buffer.concat(chunks));
          return send('226 stored');
        }
        case 'RETR': {
          const content = files.get(path(arg));
          if (!content) return send('550 no such file');
          send('150 sending');
          const ds = await dataSocket!;
          await new Promise<void>((resolve) => ds.end(content, resolve));
          return send('226 done');
        }
        case 'MLSD': {
          if (!options.mlsd) return send('500 unknown command');
          send('150 listing');
          const ds = await dataSocket!;
          const lines = [...files].filter(([p]) => p.startsWith(`${cwd}/`)).map(([p, c]) => `type=file;size=${c.length};modify=20261210100000; ${p.slice(cwd.length + 1)}`);
          await new Promise<void>((resolve) => ds.end(lines.join('\r\n') + '\r\n', resolve));
          return send('226 done');
        }
        case 'NLST': {
          send('150 listing');
          const ds = await dataSocket!;
          const names = [...files.keys()].filter((p) => p.startsWith(`${cwd}/`)).map((p) => p.slice(cwd.length + 1));
          await new Promise<void>((resolve) => ds.end(names.join('\r\n') + '\r\n', resolve));
          return send('226 done');
        }
        case 'SIZE': return files.has(path(arg)) ? send(`213 ${files.get(path(arg))!.length}`) : send('550 no');
        case 'MDTM': return files.has(path(arg)) ? send('213 20261210100000') : send('550 no');
        case 'DELE': return files.delete(path(arg)) ? send('250 deleted') : send('550 no such file');
        case 'QUIT': return send('221 bye');
        default: return send('502 not implemented');
      }
    }
  });
  return new Promise<{ port: number; files: Map<string, Buffer>; log: string[]; close(): void }>((resolve) =>
    server.listen(0, '127.0.0.1', () =>
      resolve({
        port: (server.address() as { port: number }).port,
        files,
        log,
        close: () => {
          server.close();
          dataServers.forEach((d) => d.close());
        },
      }),
    ),
  );
}

describe('FTP provider (against an in-process FTP server)', () => {
  const provider = new FtpProvider();
  let closers: Array<() => void> = [];
  afterEach(() => {
    closers.forEach((c) => c());
    closers = [];
  });
  const connect = async (options: { mlsd?: boolean } = {}, extra: Record<string, string> = {}) => {
    const server = await startFtpServer(options);
    closers.push(server.close);
    const ctx = makeContext({ host: '127.0.0.1', port: String(server.port), username: 'farm', password: 'pw', remoteDir: '/Chawli Backups', secure: 'false', ...extra }, fakeFetch().fn);
    return { server, ctx };
  };

  it('passes a real connection test (login, write, read back, delete) and creates the folder', async () => {
    const { server, ctx } = await connect({ mlsd: true });
    const result = await provider.testConnection(ctx);
    expect(result).toMatchObject({ ok: true, canWrite: true, canRead: true });
    expect(server.log).toContain('MKD /Chawli Backups');
    expect([...server.files.keys()]).toEqual([]);
    expect(server.log.some((l) => l.includes('pw'))).toBe(false);
  });

  it('uploads, lists with MLSD, downloads identical bytes and deletes', async () => {
    const { server, ctx } = await connect({ mlsd: true });
    const file = fakeBackupFile(5000);
    const stored = await provider.uploadBackup(ctx, 'one.tsmbak', file);
    expect(stored).toMatchObject({ name: 'one.tsmbak', sizeBytes: file.length });
    expect(server.files.get('/Chawli Backups/one.tsmbak')?.equals(file)).toBe(true);
    const list = await provider.listBackups(ctx);
    expect(list).toHaveLength(1);
    expect(list[0]).toMatchObject({ name: 'one.tsmbak', sizeBytes: file.length });
    expect(list[0]!.modifiedAt?.toISOString()).toBe('2026-12-10T10:00:00.000Z');
    expect((await provider.downloadBackup(ctx, 'one.tsmbak')).equals(file)).toBe(true);
    await provider.deleteBackup(ctx, 'one.tsmbak');
    expect(await provider.listBackups(ctx)).toEqual([]);
  });

  it('falls back to NLST + SIZE + MDTM when the server has no MLSD', async () => {
    const { ctx } = await connect({ mlsd: false });
    await provider.uploadBackup(ctx, 'two.tsmbak', fakeBackupFile(123));
    const list = await provider.listBackups(ctx);
    expect(list.map((b) => [b.name, b.sizeBytes])).toEqual([['two.tsmbak', 127]]);
  });

  it('reports a wrong password as a login problem, and a missing file as not found', async () => {
    const wrong = await connect({}, { password: 'bad' });
    await expect(provider.listBackups(wrong.ctx)).rejects.toBeInstanceOf(ProviderAuthError);
    const { ctx } = await connect();
    await expect(provider.downloadBackup(ctx, 'ghost.tsmbak')).rejects.toThrow(/not found/);
  });

  it('refuses a plain server when "secure" is on, with a clear explanation', async () => {
    const { ctx } = await connect({}, { secure: 'true' });
    const result = await provider.testConnection(ctx);
    expect(result.ok).toBe(false);
    expect(result.message).toMatch(/does not support secure/);
  });

  it('cannot be tricked into sending a second command through a name or path', async () => {
    const { server, ctx } = await connect();
    await expect(provider.downloadBackup(ctx, 'x\r\nDELE y')).rejects.toBeInstanceOf(ProviderConfigError);
    expect(provider.validateConfig({ host: 'h', username: 'u', password: 'bad\r\nQUIT' }).errors.password).toBeDefined();
    expect(provider.validateConfig({ host: 'h', username: 'u', password: 'p', remoteDir: '/a/../b' }).errors.remoteDir).toBeDefined();
    expect(provider.validateConfig({ host: 'ftp://h', username: 'u', password: 'p' }).errors.host).toBeDefined();
    expect(server.log.some((l) => l.startsWith('DELE y'))).toBe(false);
  });

  it('says plainly when the server cannot be reached', async () => {
    const ctx = makeContext({ host: '127.0.0.1', port: '1', username: 'u', password: 'p', secure: 'false' }, fakeFetch().fn);
    const result = await provider.testConnection(ctx);
    expect(result.ok).toBe(false);
    expect(result.message).toMatch(/could not connect/);
  });
});
