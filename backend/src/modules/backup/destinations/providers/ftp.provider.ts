import { BaseBackupProvider } from '../base-provider.js';
import { FtpClient } from '../ftp-client.js';
import { ProviderConfigError } from '../provider-errors.js';
import { BACKUP_FILE_EXTENSION, type ProviderContext, type ProviderDescriptor, type StoredBackup } from '../provider.types.js';

/** FTP and explicit FTPS: a NAS, a hosting account, or any FTP server. */
export class FtpProvider extends BaseBackupProvider {
  readonly id = 'FTP';

  describe(): ProviderDescriptor {
    return {
      id: this.id,
      label: 'FTP / FTPS server',
      kind: 'NETWORK',
      oauth: false,
      available: true,
      description: 'Any FTP server or NAS. Keep "Secure connection" on whenever the server supports it.',
      fields: [
        { key: 'host', label: 'Server address', type: 'text', required: true, secret: false, placeholder: 'ftp.example.com or 192.168.1.20' },
        { key: 'port', label: 'Port', type: 'number', required: false, secret: false, defaultValue: '21' },
        { key: 'username', label: 'Username', type: 'text', required: true, secret: false },
        { key: 'password', label: 'Password', type: 'password', required: true, secret: true },
        { key: 'remoteDir', label: 'Folder', type: 'text', required: false, secret: false, defaultValue: '/CHAWLI SMART FARMS Backups' },
        { key: 'secure', label: 'Secure connection (FTPS)', type: 'boolean', required: false, secret: false, defaultValue: 'true' },
        { key: 'allowSelfSigned', label: 'Accept a self-signed certificate', type: 'boolean', required: false, secret: false, defaultValue: 'false', help: 'Only for a NAS on your own network' },
      ],
    };
  }

  protected override validateExtra(n: Record<string, string>, errors: Record<string, string>): void {
    if (n.host && !/^[A-Za-z0-9.\-:\[\]]{1,253}$/.test(n.host)) errors.host = 'Server address looks wrong (use a name or IP address only, no ftp://)';
    if (n.remoteDir && (n.remoteDir.split('/').includes('..') || /[\u0000-\u001f\\]/.test(n.remoteDir))) errors.remoteDir = 'Folder must not contain .. or special characters';
    if (n.username && /[\u0000-\u001f]/.test(n.username)) errors.username = 'Username contains characters that are not allowed';
    if (n.password && /[\r\n\u0000]/.test(n.password)) errors.password = 'Password contains characters that are not allowed';
  }

  protected async connect(ctx: ProviderContext): Promise<string | undefined> {
    const client = await this.open(ctx);
    client.close();
    return ctx.config.host;
  }

  async uploadBackup(ctx: ProviderContext, fileName: string, data: Buffer): Promise<StoredBackup> {
    const client = await this.open(ctx);
    try {
      await client.upload(this.fileName(fileName), data);
    } finally {
      client.close();
    }
    return { ref: fileName, name: fileName, sizeBytes: data.length, modifiedAt: ctx.now() };
  }

  async listBackups(ctx: ProviderContext): Promise<StoredBackup[]> {
    const client = await this.open(ctx);
    try {
      return (await client.list())
        .filter((e) => e.name.endsWith(BACKUP_FILE_EXTENSION))
        .map((e) => ({ ref: e.name, name: e.name, sizeBytes: e.size, modifiedAt: e.modifiedAt }))
        .sort((a, b) => (b.modifiedAt?.getTime() ?? 0) - (a.modifiedAt?.getTime() ?? 0));
    } finally {
      client.close();
    }
  }

  async downloadBackup(ctx: ProviderContext, ref: string): Promise<Buffer> {
    const client = await this.open(ctx);
    try {
      return await client.download(this.fileName(ref));
    } finally {
      client.close();
    }
  }

  async deleteBackup(ctx: ProviderContext, ref: string): Promise<void> {
    const client = await this.open(ctx);
    try {
      await client.remove(this.fileName(ref));
    } finally {
      client.close();
    }
  }

  private fileName(name: string): string {
    if (name.includes('/') || name.includes('\\') || name.includes('..') || /[\u0000-\u001f]/.test(name)) throw new ProviderConfigError('That file name is not valid');
    return name;
  }

  private async open(ctx: ProviderContext): Promise<FtpClient> {
    const { host, username, password } = ctx.config;
    if (!host || !username || password === undefined) throw new ProviderConfigError('The server address, username or password is missing');
    await ctx.network.assertAllowed(host);
    const client = await FtpClient.open({
      host,
      port: Number(ctx.config.port || 21),
      username,
      password,
      secure: ctx.config.secure !== 'false',
      allowSelfSigned: ctx.config.allowSelfSigned === 'true',
    });
    try {
      await client.ensureDirectory(ctx.config.remoteDir || '/CHAWLI SMART FARMS Backups');
    } catch (error) {
      client.close();
      throw error;
    }
    return client;
  }
}
