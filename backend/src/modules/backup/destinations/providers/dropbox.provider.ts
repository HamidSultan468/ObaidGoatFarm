import { bearer, OAuthBackupProvider, type OAuthSpec } from '../base-provider.js';
import { request, requestJson } from '../http.js';
import { ProviderConfigError } from '../provider-errors.js';
import { BACKUP_FILE_EXTENSION, type ProviderContext, type ProviderDescriptor, type StoredBackup } from '../provider.types.js';

const API = 'https://api.dropboxapi.com/2';
const CONTENT = 'https://content.dropboxapi.com/2';
/** Dropbox accepts at most 150 MB in a single upload call; bigger files use an upload session in chunks. */
const SINGLE_UPLOAD_LIMIT = 100 * 1024 * 1024;
const CHUNK = 32 * 1024 * 1024;

interface DropboxEntry {
  '.tag': string;
  name: string;
  path_display?: string;
  size?: number;
  server_modified?: string;
}

/** Dropbox with OAuth 2.0 (PKCE, offline refresh token). Works inside the app folder when the Dropbox app is created with "App folder" access. */
export class DropboxProvider extends OAuthBackupProvider {
  readonly id = 'DROPBOX';
  protected readonly spec: OAuthSpec = {
    authorizeUrl: 'https://www.dropbox.com/oauth2/authorize',
    tokenUrl: 'https://api.dropboxapi.com/oauth2/token',
    scopes: ['files.content.write', 'files.content.read', 'account_info.read'],
    authorizeParams: { token_access_type: 'offline' },
  };

  describe(): ProviderDescriptor {
    return {
      id: this.id,
      label: 'Dropbox',
      kind: 'OAUTH_CLOUD',
      oauth: true,
      available: true,
      description: 'Signs in with Dropbox. Backups go to the app folder (or the folder below when the Dropbox app has full access).',
      fields: [{ key: 'folder', label: 'Folder', type: 'text', required: false, secret: false, defaultValue: '/CHAWLI SMART FARMS Backups', help: 'Inside your Dropbox / app folder' }],
    };
  }

  protected override validateExtra(n: Record<string, string>, errors: Record<string, string>): void {
    if (n.folder && (!n.folder.startsWith('/') || n.folder.includes('..') || /[\u0000-\u001f\\<>:"|?*]/.test(n.folder))) {
      errors.folder = 'Folder must start with / and not contain .. or special characters';
    }
  }

  protected async connect(ctx: ProviderContext): Promise<string | undefined> {
    const token = await this.accessToken(ctx);
    const account = await requestJson<{ email?: string; name?: { display_name?: string } }>(ctx.fetch, 'Dropbox', `${API}/users/get_current_account`, { method: 'POST', headers: bearer(token) });
    await this.ensureFolder(ctx, token);
    return account.email ?? account.name?.display_name;
  }

  async uploadBackup(ctx: ProviderContext, fileName: string, data: Buffer): Promise<StoredBackup> {
    const token = await this.accessToken(ctx);
    await this.ensureFolder(ctx, token);
    const path = `${this.folder(ctx)}/${fileName}`;
    const commit = { path, mode: 'add', autorename: true, mute: true };
    const entry =
      data.length <= SINGLE_UPLOAD_LIMIT
        ? await requestJson<DropboxEntry>(ctx.fetch, 'Dropbox upload', `${CONTENT}/files/upload`, {
            method: 'POST',
            headers: { ...bearer(token), 'Dropbox-API-Arg': asciiJson(commit), 'Content-Type': 'application/octet-stream' },
            body: data,
            timeoutMs: 600_000,
          })
        : await this.uploadInSession(ctx, token, commit, data);
    return toStored(entry);
  }

  async listBackups(ctx: ProviderContext): Promise<StoredBackup[]> {
    const token = await this.accessToken(ctx);
    const found: StoredBackup[] = [];
    let page = await this.listPage(ctx, token, `${API}/files/list_folder`, { path: this.folder(ctx), limit: 200 });
    for (;;) {
      if (!page) return found;
      for (const entry of page.entries) if (entry['.tag'] === 'file' && entry.name.endsWith(BACKUP_FILE_EXTENSION)) found.push(toStored(entry));
      if (!page.has_more) break;
      page = await this.listPage(ctx, token, `${API}/files/list_folder/continue`, { cursor: page.cursor });
    }
    return found.sort((a, b) => (b.modifiedAt?.getTime() ?? 0) - (a.modifiedAt?.getTime() ?? 0));
  }

  async downloadBackup(ctx: ProviderContext, ref: string): Promise<Buffer> {
    const token = await this.accessToken(ctx);
    this.assertInFolder(ctx, ref);
    const response = await request(ctx.fetch, 'Dropbox download', `${CONTENT}/files/download`, {
      method: 'POST',
      headers: { ...bearer(token), 'Dropbox-API-Arg': asciiJson({ path: ref }) },
      timeoutMs: 600_000,
    });
    return Buffer.from(await response.arrayBuffer());
  }

  async deleteBackup(ctx: ProviderContext, ref: string): Promise<void> {
    const token = await this.accessToken(ctx);
    this.assertInFolder(ctx, ref);
    await request(ctx.fetch, 'Dropbox delete', `${API}/files/delete_v2`, {
      method: 'POST',
      headers: { ...bearer(token), 'Content-Type': 'application/json' },
      body: JSON.stringify({ path: ref }),
      okStatuses: [409],
    });
  }

  protected async revokeGrant(ctx: ProviderContext): Promise<void> {
    const token = ctx.config.accessToken;
    if (!token) return;
    await request(ctx.fetch, 'Dropbox disconnect', `${API}/auth/token/revoke`, { method: 'POST', headers: bearer(token), okStatuses: [401] });
  }

  private folder(ctx: ProviderContext): string {
    const folder = (ctx.config.folder || '/CHAWLI SMART FARMS Backups').replace(/\/+$/, '');
    return folder === '' ? '/CHAWLI SMART FARMS Backups' : folder;
  }

  private assertInFolder(ctx: ProviderContext, ref: string): void {
    if (!ref.toLowerCase().startsWith(`${this.folder(ctx).toLowerCase()}/`) || ref.includes('..')) throw new ProviderConfigError('That file is outside the backup folder');
  }

  private async ensureFolder(ctx: ProviderContext, token: string): Promise<void> {
    // 409 = already exists, which is fine.
    await request(ctx.fetch, 'Dropbox', `${API}/files/create_folder_v2`, {
      method: 'POST',
      headers: { ...bearer(token), 'Content-Type': 'application/json' },
      body: JSON.stringify({ path: this.folder(ctx), autorename: false }),
      okStatuses: [409],
    });
  }

  private async listPage(ctx: ProviderContext, token: string, url: string, body: Record<string, unknown>) {
    const response = await request(ctx.fetch, 'Dropbox', url, {
      method: 'POST',
      headers: { ...bearer(token), 'Content-Type': 'application/json' },
      body: JSON.stringify(body),
      okStatuses: [409],
    });
    // 409 on a folder that does not exist yet: nothing has been uploaded.
    if (response.status === 409) return null;
    return (await response.json()) as { entries: DropboxEntry[]; cursor: string; has_more: boolean };
  }

  private async uploadInSession(ctx: ProviderContext, token: string, commit: Record<string, unknown>, data: Buffer): Promise<DropboxEntry> {
    const headers = (arg: unknown) => ({ ...bearer(token), 'Dropbox-API-Arg': asciiJson(arg), 'Content-Type': 'application/octet-stream' });
    const first = data.subarray(0, CHUNK);
    const started = await requestJson<{ session_id: string }>(ctx.fetch, 'Dropbox upload', `${CONTENT}/files/upload_session/start`, {
      method: 'POST',
      headers: headers({ close: false }),
      body: first,
      timeoutMs: 600_000,
    });
    let offset = first.length;
    while (data.length - offset > CHUNK) {
      await request(ctx.fetch, 'Dropbox upload', `${CONTENT}/files/upload_session/append_v2`, {
        method: 'POST',
        headers: headers({ cursor: { session_id: started.session_id, offset }, close: false }),
        body: data.subarray(offset, offset + CHUNK),
        timeoutMs: 600_000,
      });
      offset += CHUNK;
    }
    return requestJson<DropboxEntry>(ctx.fetch, 'Dropbox upload', `${CONTENT}/files/upload_session/finish`, {
      method: 'POST',
      headers: headers({ cursor: { session_id: started.session_id, offset }, commit }),
      body: data.subarray(offset),
      timeoutMs: 600_000,
    });
  }
}

/** HTTP headers must be ASCII: escape anything above 0x7e the way Dropbox documents. */
function asciiJson(value: unknown): string {
  return JSON.stringify(value).replace(/[\u007f-\uffff]/g, (c) => `\\u${c.charCodeAt(0).toString(16).padStart(4, '0')}`);
}

function toStored(entry: DropboxEntry): StoredBackup {
  return { ref: entry.path_display ?? entry.name, name: entry.name, sizeBytes: entry.size ?? 0, modifiedAt: entry.server_modified ? new Date(entry.server_modified) : null };
}
