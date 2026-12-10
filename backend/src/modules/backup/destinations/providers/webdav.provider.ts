import { BaseBackupProvider } from '../base-provider.js';
import { parseHttpUrl, request } from '../http.js';
import { ProviderConfigError } from '../provider-errors.js';
import { BACKUP_FILE_EXTENSION, type ProviderContext, type ProviderDescriptor, type StoredBackup } from '../provider.types.js';
import { blocks, has, text } from '../xml.js';

const PROPFIND_BODY =
  '<?xml version="1.0" encoding="utf-8"?><d:propfind xmlns:d="DAV:"><d:prop><d:getcontentlength/><d:getlastmodified/><d:resourcetype/></d:prop></d:propfind>';

/** WebDAV: Nextcloud, ownCloud, Synology / QNAP / TrueNAS WebDAV, Apache, nginx, any standards-compliant server. */
export class WebDavProvider extends BaseBackupProvider {
  readonly id = 'WEBDAV';

  describe(): ProviderDescriptor {
    return {
      id: this.id,
      label: 'LAN / NAS (WebDAV)',
      kind: 'NETWORK',
      oauth: false,
      available: true,
      description: 'A NAS or private cloud that speaks WebDAV (Synology, QNAP, Nextcloud, ownCloud). Backups go into the folder below.',
      fields: [
        { key: 'url', label: 'WebDAV address', type: 'url', required: true, secret: false, placeholder: 'https://nas.local:5006' },
        { key: 'username', label: 'Username', type: 'text', required: true, secret: false },
        { key: 'password', label: 'Password', type: 'password', required: true, secret: true },
        { key: 'remotePath', label: 'Folder', type: 'text', required: false, secret: false, defaultValue: 'CHAWLI SMART FARMS Backups' },
      ],
    };
  }

  protected override validateExtra(n: Record<string, string>, errors: Record<string, string>): void {
    if (n.url) {
      try {
        const url = parseHttpUrl(n.url, 'WebDAV address');
        if (url.search || url.hash) errors.url = 'WebDAV address must not contain ? or #';
      } catch (error) {
        errors.url = (error as Error).message;
      }
    }
    if (n.remotePath && (n.remotePath.split('/').includes('..') || /[\u0000-\u001f\\]/.test(n.remotePath))) errors.remotePath = 'Folder must not contain .. or special characters';
  }

  protected async connect(ctx: ProviderContext): Promise<string | undefined> {
    await this.ensureFolder(ctx);
    const response = await this.call(ctx, 'PROPFIND', this.folderUrl(ctx), { headers: { Depth: '0', 'Content-Type': 'application/xml' }, body: PROPFIND_BODY });
    await response.text();
    return new URL(ctx.config.url!).host;
  }

  async uploadBackup(ctx: ProviderContext, fileName: string, data: Buffer): Promise<StoredBackup> {
    await this.ensureFolder(ctx);
    await this.call(ctx, 'PUT', this.fileUrl(ctx, fileName), { body: data, headers: { 'Content-Type': 'application/octet-stream' }, timeoutMs: 600_000 });
    return { ref: fileName, name: fileName, sizeBytes: data.length, modifiedAt: ctx.now() };
  }

  async listBackups(ctx: ProviderContext): Promise<StoredBackup[]> {
    const response = await this.call(ctx, 'PROPFIND', this.folderUrl(ctx), {
      headers: { Depth: '1', 'Content-Type': 'application/xml' },
      body: PROPFIND_BODY,
      okStatuses: [404],
    });
    if (response.status === 404) return [];
    const xml = await response.text();
    const found: StoredBackup[] = [];
    for (const item of blocks(xml, 'response')) {
      const href = text(item, 'href');
      if (!href || has(item, 'collection')) continue;
      const name = decodeURIComponent(href.replace(/\/+$/, '').split('/').pop() ?? '');
      if (!name.endsWith(BACKUP_FILE_EXTENSION)) continue;
      const modified = text(item, 'getlastmodified');
      found.push({ ref: name, name, sizeBytes: Number(text(item, 'getcontentlength') ?? 0), modifiedAt: modified ? new Date(modified) : null });
    }
    return found.sort((a, b) => (b.modifiedAt?.getTime() ?? 0) - (a.modifiedAt?.getTime() ?? 0));
  }

  async downloadBackup(ctx: ProviderContext, ref: string): Promise<Buffer> {
    const response = await this.call(ctx, 'GET', this.fileUrl(ctx, ref), { timeoutMs: 600_000 });
    return Buffer.from(await response.arrayBuffer());
  }

  async deleteBackup(ctx: ProviderContext, ref: string): Promise<void> {
    await this.call(ctx, 'DELETE', this.fileUrl(ctx, ref), { okStatuses: [404] });
  }

  // --- internals -------------------------------------------------------------

  private segments(ctx: ProviderContext): string[] {
    return (ctx.config.remotePath || 'CHAWLI SMART FARMS Backups').split('/').filter((s) => s !== '' && s !== '.');
  }

  private baseUrl(ctx: ProviderContext): string {
    return ctx.config.url!.replace(/\/+$/, '');
  }

  private folderUrl(ctx: ProviderContext, depth = this.segments(ctx).length): string {
    return [this.baseUrl(ctx), ...this.segments(ctx).slice(0, depth).map(encodeURIComponent)].join('/') + '/';
  }

  private fileUrl(ctx: ProviderContext, name: string): string {
    if (name.includes('/') || name.includes('\\') || name.includes('..') || /[\u0000-\u001f]/.test(name)) throw new ProviderConfigError('That file name is not valid');
    return `${this.folderUrl(ctx).replace(/\/$/, '')}/${encodeURIComponent(name)}`;
  }

  /** MKCOL each missing level; 405 means it already exists. */
  private async ensureFolder(ctx: ProviderContext): Promise<void> {
    for (let depth = 1; depth <= this.segments(ctx).length; depth++) {
      await this.call(ctx, 'MKCOL', this.folderUrl(ctx, depth), { okStatuses: [405] });
    }
  }

  private async call(
    ctx: ProviderContext,
    method: string,
    url: string,
    options: { headers?: Record<string, string>; body?: BodyInit | Buffer; timeoutMs?: number; okStatuses?: number[] } = {},
  ): Promise<Response> {
    const { username, password } = ctx.config;
    if (!username || !password) throw new ProviderConfigError('The username or password is missing');
    await ctx.network.assertAllowed(new URL(url).hostname);
    return request(ctx.fetch, 'WebDAV server', url, {
      method,
      redirect: 'manual',
      headers: { Authorization: `Basic ${Buffer.from(`${username}:${password}`, 'utf8').toString('base64')}`, ...options.headers },
      body: options.body,
      timeoutMs: options.timeoutMs,
      okStatuses: options.okStatuses,
    });
  }
}
