import { createHash } from 'node:crypto';
import { BaseBackupProvider } from '../base-provider.js';
import { ProviderAuthError, ProviderConfigError, ProviderError, ProviderNotFoundError, ProviderUnavailableError } from '../provider-errors.js';
import { BACKUP_FILE_EXTENSION, type ProviderContext, type ProviderDescriptor, type StoredBackup } from '../provider.types.js';

/** The slice of the `ssh2` package this provider uses (the package is optional and not bundled). */
interface Ssh2Client {
  on(event: string, handler: (...args: unknown[]) => void): Ssh2Client;
  connect(options: Record<string, unknown>): void;
  sftp(callback: (error: Error | undefined, sftp: Sftp) => void): void;
  end(): void;
}
interface SftpEntry {
  filename: string;
  attrs: { size: number; mtime: number; isFile(): boolean };
}
interface Sftp {
  writeFile(path: string, data: Buffer, callback: (error?: Error) => void): void;
  readFile(path: string, callback: (error: Error | undefined, data: Buffer) => void): void;
  readdir(path: string, callback: (error: Error | undefined, list: SftpEntry[]) => void): void;
  unlink(path: string, callback: (error?: Error) => void): void;
  mkdir(path: string, callback: (error?: Error) => void): void;
}
type Ssh2Module = { Client: new () => Ssh2Client };

/** Loaded on demand so the server runs without the package; SFTP works once `npm install ssh2` was approved and run. */
async function loadSsh2(): Promise<Ssh2Module> {
  const name = 'ssh2';
  try {
    return (await import(name)) as Ssh2Module;
  } catch {
    throw new ProviderUnavailableError('SFTP is not installed on this server. The server administrator must run "npm install ssh2" in the backend folder.');
  }
}

/** SFTP (SSH file transfer) with a username and password. The server's identity is pinned the first time you connect. */
export class SftpProvider extends BaseBackupProvider {
  readonly id = 'SFTP';

  /** Overridable for tests. */
  constructor(private readonly load: () => Promise<Ssh2Module> = loadSsh2) {
    super();
  }

  describe(): ProviderDescriptor {
    return {
      id: this.id,
      label: 'SFTP server',
      kind: 'NETWORK',
      oauth: false,
      available: true,
      description: 'A server reached over SSH (a Linux server, a NAS with SSH). The server\'s identity is remembered at the first successful test and checked every time after.',
      fields: [
        { key: 'host', label: 'Server address', type: 'text', required: true, secret: false },
        { key: 'port', label: 'Port', type: 'number', required: false, secret: false, defaultValue: '22' },
        { key: 'username', label: 'Username', type: 'text', required: true, secret: false },
        { key: 'password', label: 'Password', type: 'password', required: true, secret: true },
        { key: 'remoteDir', label: 'Folder', type: 'text', required: false, secret: false, defaultValue: '/CHAWLI SMART FARMS Backups' },
      ],
    };
  }

  protected override validateExtra(n: Record<string, string>, errors: Record<string, string>): void {
    if (n.host && !/^[A-Za-z0-9.\-:\[\]]{1,253}$/.test(n.host)) errors.host = 'Server address looks wrong (use a name or IP address only)';
    if (n.remoteDir && (n.remoteDir.split('/').includes('..') || /[\u0000-\u001f\\]/.test(n.remoteDir))) errors.remoteDir = 'Folder must not contain .. or special characters';
  }

  protected async connect(ctx: ProviderContext): Promise<string | undefined> {
    await this.session(ctx, async () => undefined);
    return ctx.config.host;
  }

  async uploadBackup(ctx: ProviderContext, fileName: string, data: Buffer): Promise<StoredBackup> {
    await this.session(ctx, async (sftp, dir) => {
      await new Promise<void>((resolve, reject) => sftp.writeFile(`${dir}/${this.name(fileName)}`, data, (e) => (e ? reject(e) : resolve())));
    });
    return { ref: fileName, name: fileName, sizeBytes: data.length, modifiedAt: ctx.now() };
  }

  async listBackups(ctx: ProviderContext): Promise<StoredBackup[]> {
    return this.session(ctx, async (sftp, dir) => {
      const list = await new Promise<SftpEntry[]>((resolve, reject) => sftp.readdir(dir, (e, entries) => (e ? reject(e) : resolve(entries))));
      return list
        .filter((e) => e.attrs.isFile() && e.filename.endsWith(BACKUP_FILE_EXTENSION))
        .map((e) => ({ ref: e.filename, name: e.filename, sizeBytes: e.attrs.size, modifiedAt: new Date(e.attrs.mtime * 1000) }))
        .sort((a, b) => (b.modifiedAt?.getTime() ?? 0) - (a.modifiedAt?.getTime() ?? 0));
    });
  }

  async downloadBackup(ctx: ProviderContext, ref: string): Promise<Buffer> {
    return this.session(ctx, (sftp, dir) => new Promise<Buffer>((resolve, reject) => sftp.readFile(`${dir}/${this.name(ref)}`, (e, data) => (e ? reject(e) : resolve(data)))));
  }

  async deleteBackup(ctx: ProviderContext, ref: string): Promise<void> {
    await this.session(ctx, (sftp, dir) => new Promise<void>((resolve) => sftp.unlink(`${dir}/${this.name(ref)}`, () => resolve())));
  }

  private name(name: string): string {
    if (name.includes('/') || name.includes('\\') || name.includes('..') || /[\u0000-\u001f]/.test(name)) throw new ProviderConfigError('That file name is not valid');
    return name;
  }

  /** Opens one SSH session, makes sure the folder exists, runs [work], always closes. */
  private async session<T>(ctx: ProviderContext, work: (sftp: Sftp, dir: string) => Promise<T>): Promise<T> {
    const { host, username, password } = ctx.config;
    if (!host || !username || password === undefined) throw new ProviderConfigError('The server address, username or password is missing');
    await ctx.network.assertAllowed(host);
    const { Client } = await this.load();
    const pinned = ctx.config.hostKeyFingerprint;
    let seen: string | undefined;
    const client = new Client();
    const sftp = await new Promise<Sftp>((resolve, reject) => {
      client
        .on('ready', () => client.sftp((error, s) => (error ? reject(new ProviderUnavailableError(`SFTP server: ${error.message}`)) : resolve(s))))
        .on('error', (error) => {
          const message = (error as Error).message;
          reject(/authentication/i.test(message) ? new ProviderAuthError('SFTP server: the username or password is wrong') : new ProviderUnavailableError(`SFTP server: could not connect (${message})`));
        })
        .connect({
          host,
          port: Number(ctx.config.port || 22),
          username,
          password,
          readyTimeout: 20_000,
          hostVerifier: (key: unknown) => {
            seen = `SHA256:${createHash('sha256').update(key as Buffer).digest('base64')}`;
            return !pinned || pinned === seen;
          },
        });
    }).catch((error: unknown) => {
      client.end();
      if (pinned && seen && pinned !== seen) throw new ProviderAuthError('The SFTP server\'s identity changed. Disconnect and set it up again only if you expected this.');
      throw error;
    });
    try {
      if (!pinned && seen) {
        await ctx.persist({ hostKeyFingerprint: seen });
        ctx.config.hostKeyFingerprint = seen;
      }
      const dir = (ctx.config.remoteDir || '/CHAWLI SMART FARMS Backups').replace(/\/+$/, '') || '/';
      let current = '';
      for (const part of dir.split('/').filter(Boolean)) {
        current += `/${part}`;
        await new Promise<void>((resolve) => sftp.mkdir(current, () => resolve())); // exists is fine; a real problem shows on first use
      }
      return await work(sftp, dir);
    } catch (error) {
      if (error instanceof ProviderError) throw error;
      const message = (error as Error).message ?? 'error';
      if (/no such file/i.test(message)) throw new ProviderNotFoundError('SFTP server: file or folder not found');
      throw new ProviderUnavailableError(`SFTP server: ${message}`);
    } finally {
      client.end();
    }
  }
}
