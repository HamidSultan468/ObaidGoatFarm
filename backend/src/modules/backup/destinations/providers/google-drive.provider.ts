import { bearer, OAuthBackupProvider, type OAuthSpec } from '../base-provider.js';
import { request, requestJson } from '../http.js';
import { ProviderError, ProviderUnavailableError } from '../provider-errors.js';
import { BACKUP_FILE_EXTENSION, type ProviderContext, type ProviderDescriptor, type StoredBackup } from '../provider.types.js';

/** The folder this app creates in the owner's Drive. With the drive.file scope the app can see ONLY files it created itself. */
export const GOOGLE_DRIVE_FOLDER_NAME = 'CHAWLI SMART FARMS Backups';

const API = 'https://www.googleapis.com/drive/v3';
const UPLOAD = 'https://www.googleapis.com/upload/drive/v3';

interface DriveFile {
  id: string;
  name: string;
  size?: string;
  modifiedTime?: string;
}

/** Google Drive with OAuth 2.0 and the narrow `drive.file` scope. */
export class GoogleDriveProvider extends OAuthBackupProvider {
  readonly id = 'GOOGLE_DRIVE';
  protected readonly spec: OAuthSpec = {
    authorizeUrl: 'https://accounts.google.com/o/oauth2/v2/auth',
    tokenUrl: 'https://oauth2.googleapis.com/token',
    scopes: ['https://www.googleapis.com/auth/drive.file', 'https://www.googleapis.com/auth/userinfo.email'],
    // offline + consent so Google returns a refresh token every time the owner connects.
    authorizeParams: { access_type: 'offline', prompt: 'consent', include_granted_scopes: 'true' },
  };

  describe(): ProviderDescriptor {
    return {
      id: this.id,
      label: 'Google Drive',
      kind: 'OAUTH_CLOUD',
      oauth: true,
      available: true,
      description: `Signs in with Google and keeps backups in a folder named "${GOOGLE_DRIVE_FOLDER_NAME}". The app can only see files it created itself.`,
      fields: [],
    };
  }

  protected async connect(ctx: ProviderContext): Promise<string | undefined> {
    const token = await this.accessToken(ctx);
    const about = await requestJson<{ user?: { emailAddress?: string; displayName?: string } }>(ctx.fetch, 'Google Drive', `${API}/about?fields=user(emailAddress,displayName)`, {
      headers: bearer(token),
    });
    await this.folderId(ctx);
    return about.user?.emailAddress ?? about.user?.displayName;
  }

  async uploadBackup(ctx: ProviderContext, fileName: string, data: Buffer): Promise<StoredBackup> {
    const token = await this.accessToken(ctx);
    const parent = await this.folderId(ctx);
    // Resumable upload in one request: works for any size, unlike the 5 MB multipart limit.
    const start = await request(ctx.fetch, 'Google Drive upload', `${UPLOAD}/files?uploadType=resumable&fields=id,name,size,modifiedTime`, {
      method: 'POST',
      headers: { ...bearer(token), 'Content-Type': 'application/json; charset=UTF-8', 'X-Upload-Content-Type': 'application/octet-stream', 'X-Upload-Content-Length': String(data.length) },
      body: JSON.stringify({ name: fileName, parents: [parent], mimeType: 'application/octet-stream' }),
    });
    const location = start.headers.get('location');
    if (!location) throw new ProviderUnavailableError('Google Drive upload: no upload address was returned');
    const done = await requestJson<DriveFile>(ctx.fetch, 'Google Drive upload', location, {
      method: 'PUT',
      headers: { 'Content-Type': 'application/octet-stream', 'Content-Length': String(data.length) },
      body: data,
      timeoutMs: 600_000,
    });
    return toStored(done);
  }

  async listBackups(ctx: ProviderContext): Promise<StoredBackup[]> {
    const token = await this.accessToken(ctx);
    const parent = await this.folderId(ctx);
    const found: StoredBackup[] = [];
    let pageToken: string | undefined;
    do {
      const params = new URLSearchParams({
        q: `'${parent}' in parents and trashed = false`,
        fields: 'nextPageToken,files(id,name,size,modifiedTime)',
        orderBy: 'modifiedTime desc',
        pageSize: '100',
        ...(pageToken ? { pageToken } : {}),
      });
      const page = await requestJson<{ files?: DriveFile[]; nextPageToken?: string }>(ctx.fetch, 'Google Drive', `${API}/files?${params}`, { headers: bearer(token) });
      for (const file of page.files ?? []) if (file.name.endsWith(BACKUP_FILE_EXTENSION)) found.push(toStored(file));
      pageToken = page.nextPageToken;
    } while (pageToken);
    return found;
  }

  async downloadBackup(ctx: ProviderContext, ref: string): Promise<Buffer> {
    const token = await this.accessToken(ctx);
    const response = await request(ctx.fetch, 'Google Drive download', `${API}/files/${encodeURIComponent(ref)}?alt=media`, { headers: bearer(token), timeoutMs: 600_000 });
    return Buffer.from(await response.arrayBuffer());
  }

  async deleteBackup(ctx: ProviderContext, ref: string): Promise<void> {
    const token = await this.accessToken(ctx);
    await request(ctx.fetch, 'Google Drive delete', `${API}/files/${encodeURIComponent(ref)}`, { method: 'DELETE', headers: bearer(token), okStatuses: [404] });
  }

  protected async revokeGrant(ctx: ProviderContext): Promise<void> {
    const token = ctx.config.refreshToken || ctx.config.accessToken;
    if (!token) return;
    await request(ctx.fetch, 'Google Drive disconnect', 'https://oauth2.googleapis.com/revoke', {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: new URLSearchParams({ token }).toString(),
      okStatuses: [400],
    });
  }

  /** The backups folder: found by name among files this app created, else created. Remembered in the settings. */
  private async folderId(ctx: ProviderContext): Promise<string> {
    const token = await this.accessToken(ctx);
    const known = ctx.config.folderId;
    if (known) {
      const check = await request(ctx.fetch, 'Google Drive', `${API}/files/${encodeURIComponent(known)}?fields=id,trashed`, { headers: bearer(token), okStatuses: [404] });
      if (check.ok && !((await check.json()) as { trashed?: boolean }).trashed) return known;
    }
    const q = `name = '${GOOGLE_DRIVE_FOLDER_NAME}' and mimeType = 'application/vnd.google-apps.folder' and trashed = false`;
    const search = await requestJson<{ files?: DriveFile[] }>(ctx.fetch, 'Google Drive', `${API}/files?${new URLSearchParams({ q, fields: 'files(id)', pageSize: '1' })}`, { headers: bearer(token) });
    let id = search.files?.[0]?.id;
    if (!id) {
      const created = await requestJson<{ id?: string }>(ctx.fetch, 'Google Drive', `${API}/files?fields=id`, {
        method: 'POST',
        headers: { ...bearer(token), 'Content-Type': 'application/json' },
        body: JSON.stringify({ name: GOOGLE_DRIVE_FOLDER_NAME, mimeType: 'application/vnd.google-apps.folder' }),
      });
      id = created.id;
    }
    if (!id) throw new ProviderError('Google Drive: the backup folder could not be created');
    await ctx.persist({ folderId: id });
    ctx.config.folderId = id;
    return id;
  }
}

function toStored(file: DriveFile): StoredBackup {
  return { ref: file.id, name: file.name, sizeBytes: Number(file.size ?? 0), modifiedAt: file.modifiedTime ? new Date(file.modifiedTime) : null };
}
