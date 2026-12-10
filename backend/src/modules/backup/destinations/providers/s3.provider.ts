import { encodeRfc3986, signAwsRequest } from '../aws-sigv4.js';
import { BaseBackupProvider } from '../base-provider.js';
import { parseHttpUrl, request } from '../http.js';
import { ProviderConfigError } from '../provider-errors.js';
import { BACKUP_FILE_EXTENSION, type ProviderContext, type ProviderDescriptor, type StoredBackup } from '../provider.types.js';
import { blocks, text } from '../xml.js';

/** Amazon S3 and anything S3-compatible: Cloudflare R2, MinIO, Wasabi, Backblaze B2, DigitalOcean Spaces. */
export class S3Provider extends BaseBackupProvider {
  readonly id = 'S3';

  describe(): ProviderDescriptor {
    return {
      id: this.id,
      label: 'Amazon S3 / Cloudflare R2',
      kind: 'OBJECT_STORE',
      oauth: false,
      available: true,
      description: 'Any S3-compatible bucket. Leave the endpoint empty for Amazon S3; for Cloudflare R2 use https://<account-id>.r2.cloudflarestorage.com and region auto.',
      fields: [
        { key: 'endpoint', label: 'Endpoint URL', type: 'url', required: false, secret: false, placeholder: 'https://<account-id>.r2.cloudflarestorage.com', help: 'Empty = Amazon S3' },
        { key: 'region', label: 'Region', type: 'text', required: true, secret: false, defaultValue: 'us-east-1', placeholder: 'us-east-1 (R2: auto)' },
        { key: 'bucket', label: 'Bucket', type: 'text', required: true, secret: false },
        { key: 'accessKeyId', label: 'Access key ID', type: 'text', required: true, secret: false },
        { key: 'secretAccessKey', label: 'Secret access key', type: 'password', required: true, secret: true },
        { key: 'prefix', label: 'Folder prefix', type: 'text', required: false, secret: false, defaultValue: 'chawli-smart-farms-backups/' },
        { key: 'forcePathStyle', label: 'Path-style addressing', type: 'boolean', required: false, secret: false, defaultValue: 'true', help: 'Keep on for R2, MinIO and most compatible services' },
      ],
    };
  }

  protected override validateExtra(n: Record<string, string>, errors: Record<string, string>): void {
    if (n.endpoint) {
      try {
        const url = parseHttpUrl(n.endpoint, 'Endpoint URL');
        if (url.search || url.hash) errors.endpoint = 'Endpoint URL must not contain ? or #';
      } catch (error) {
        errors.endpoint = (error as Error).message;
      }
    }
    if (n.region && !/^[a-z0-9-]{2,30}$/.test(n.region)) errors.region = 'Region looks wrong (example: us-east-1, or auto for R2)';
    if (n.bucket && !/^[a-z0-9][a-z0-9._-]{1,61}[a-z0-9]$/.test(n.bucket)) errors.bucket = 'Bucket name looks wrong (3-63 lowercase letters, digits, dots, dashes)';
    if (n.prefix !== undefined && (n.prefix.includes('..') || n.prefix.startsWith('/') || /[\u0000-\u001f\\]/.test(n.prefix))) {
      errors.prefix = 'Folder prefix must not start with / or contain ..';
    }
    if (n.accessKeyId && !/^[\w+=,.@-]{8,128}$/.test(n.accessKeyId)) errors.accessKeyId = 'Access key ID looks wrong';
  }

  protected async connect(ctx: ProviderContext): Promise<string | undefined> {
    await this.call(ctx, 'GET', '', { query: { 'list-type': '2', 'max-keys': '1' } });
    return `${ctx.config.bucket}${ctx.config.endpoint ? '' : ` (${ctx.config.region})`}`;
  }

  async uploadBackup(ctx: ProviderContext, fileName: string, data: Buffer): Promise<StoredBackup> {
    const key = this.keyFor(ctx, fileName);
    await this.call(ctx, 'PUT', key, { body: data, headers: { 'Content-Type': 'application/octet-stream' }, timeoutMs: 600_000 });
    return { ref: key, name: fileName, sizeBytes: data.length, modifiedAt: ctx.now() };
  }

  async listBackups(ctx: ProviderContext): Promise<StoredBackup[]> {
    const found: StoredBackup[] = [];
    let token: string | null = null;
    do {
      const response = await this.call(ctx, 'GET', '', {
        query: { 'list-type': '2', prefix: this.prefix(ctx), ...(token ? { 'continuation-token': token } : {}) },
      });
      const xml = await response.text();
      for (const item of blocks(xml, 'Contents')) {
        const key = text(item, 'Key');
        if (!key || !key.endsWith(BACKUP_FILE_EXTENSION)) continue;
        const modified = text(item, 'LastModified');
        found.push({ ref: key, name: key.slice(key.lastIndexOf('/') + 1), sizeBytes: Number(text(item, 'Size') ?? 0), modifiedAt: modified ? new Date(modified) : null });
      }
      token = text(xml, 'IsTruncated') === 'true' ? text(xml, 'NextContinuationToken') : null;
    } while (token);
    return found.sort((a, b) => (b.modifiedAt?.getTime() ?? 0) - (a.modifiedAt?.getTime() ?? 0));
  }

  async downloadBackup(ctx: ProviderContext, ref: string): Promise<Buffer> {
    this.assertInsidePrefix(ctx, ref);
    const response = await this.call(ctx, 'GET', ref, { timeoutMs: 600_000 });
    return Buffer.from(await response.arrayBuffer());
  }

  async deleteBackup(ctx: ProviderContext, ref: string): Promise<void> {
    this.assertInsidePrefix(ctx, ref);
    await this.call(ctx, 'DELETE', ref, { okStatuses: [404] });
  }

  // --- internals -------------------------------------------------------------

  private prefix(ctx: ProviderContext): string {
    const prefix = ctx.config.prefix ?? 'chawli-smart-farms-backups/';
    return prefix === '' || prefix.endsWith('/') ? prefix : `${prefix}/`;
  }

  private keyFor(ctx: ProviderContext, fileName: string): string {
    return `${this.prefix(ctx)}${fileName}`;
  }

  /** A ref comes from our own listing, but never trust it: keep every key inside the configured prefix. */
  private assertInsidePrefix(ctx: ProviderContext, key: string): void {
    if (!key.startsWith(this.prefix(ctx)) || key.includes('..')) throw new ProviderConfigError('That file is outside the backup folder');
  }

  private async call(
    ctx: ProviderContext,
    method: string,
    key: string,
    options: { query?: Record<string, string>; body?: Buffer; headers?: Record<string, string>; timeoutMs?: number; okStatuses?: number[] } = {},
  ): Promise<Response> {
    const { accessKeyId, secretAccessKey, bucket } = ctx.config;
    const region = ctx.config.region || 'us-east-1';
    if (!accessKeyId || !secretAccessKey || !bucket) throw new ProviderConfigError('The access keys or bucket are missing');
    const url = this.buildUrl(ctx, key, options.query);
    await ctx.network.assertAllowed(url.hostname);
    const headers = signAwsRequest({
      method,
      url,
      region,
      service: 's3',
      accessKeyId,
      secretAccessKey,
      headers: options.headers,
      body: options.body,
      now: ctx.now(),
    });
    return request(ctx.fetch, 'S3 storage', url.toString(), {
      method,
      headers,
      body: options.body,
      redirect: 'manual',
      timeoutMs: options.timeoutMs,
      okStatuses: options.okStatuses,
    });
  }

  private buildUrl(ctx: ProviderContext, key: string, query: Record<string, string> = {}): URL {
    const { endpoint, bucket } = ctx.config;
    const region = ctx.config.region || 'us-east-1';
    const encodedKey = key.split('/').map(encodeRfc3986).join('/');
    const pathStyle = ctx.config.forcePathStyle !== 'false' || bucket!.includes('.');
    let url: URL;
    if (endpoint) {
      const base = parseHttpUrl(endpoint, 'Endpoint URL');
      const basePath = base.pathname.replace(/\/+$/, '');
      url = pathStyle
        ? new URL(`${base.protocol}//${base.host}${basePath}/${bucket}${key ? `/${encodedKey}` : '/'}`)
        : new URL(`${base.protocol}//${bucket}.${base.host}${basePath}${key ? `/${encodedKey}` : '/'}`);
    } else {
      url = pathStyle
        ? new URL(`https://s3.${region}.amazonaws.com/${bucket}${key ? `/${encodedKey}` : '/'}`)
        : new URL(`https://${bucket}.s3.${region}.amazonaws.com${key ? `/${encodedKey}` : '/'}`);
    }
    for (const [name, value] of Object.entries(query)) url.searchParams.set(name, value);
    return url;
  }
}
