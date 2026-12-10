import { bearer, OAuthBackupProvider, type OAuthSpec } from '../base-provider.js';
import { request, requestJson } from '../http.js';
import { ProviderUnavailableError } from '../provider-errors.js';
import { BACKUP_FILE_EXTENSION, type OAuthStartInput, type ProviderContext, type ProviderDescriptor, type StoredBackup } from '../provider.types.js';

const GRAPH = 'https://graph.microsoft.com/v1.0';
const APP_ROOT = `${GRAPH}/me/drive/special/approot`;
/** Graph accepts a simple PUT up to 4 MB; bigger files need an upload session sent in chunks (multiples of 320 KiB). */
const SIMPLE_LIMIT = 4 * 1024 * 1024;
const CHUNK = 320 * 1024 * 16;

interface GraphItem {
  id: string;
  name: string;
  size?: number;
  lastModifiedDateTime?: string;
  folder?: unknown;
}

/** OneDrive through Microsoft Graph. Uses the app's own folder (Files.ReadWrite.AppFolder), so it never sees the rest of the drive. */
export class OneDriveProvider extends OAuthBackupProvider {
  readonly id = 'ONEDRIVE';
  protected readonly spec: OAuthSpec = {
    authorizeUrl: 'https://login.microsoftonline.com/common/oauth2/v2.0/authorize',
    tokenUrl: 'https://login.microsoftonline.com/common/oauth2/v2.0/token',
    scopes: ['offline_access', 'User.Read', 'Files.ReadWrite.AppFolder'],
    authorizeParams: { response_mode: 'query', prompt: 'select_account' },
  };

  describe(): ProviderDescriptor {
    return {
      id: this.id,
      label: 'Microsoft OneDrive',
      kind: 'OAUTH_CLOUD',
      oauth: true,
      available: true,
      description: 'Signs in with a Microsoft account. Backups go to this app\'s own folder in OneDrive (Apps / CHAWLI SMART FARMS).',
      fields: [],
    };
  }

  protected override authorizeUrlFor(input: OAuthStartInput): string {
    return `https://login.microsoftonline.com/${input.tenant ?? 'common'}/oauth2/v2.0/authorize`;
  }

  protected override tokenUrl(ctx: ProviderContext): string {
    return `https://login.microsoftonline.com/${ctx.oauthClient?.tenant ?? 'common'}/oauth2/v2.0/token`;
  }

  protected async connect(ctx: ProviderContext): Promise<string | undefined> {
    const token = await this.accessToken(ctx);
    const me = await requestJson<{ mail?: string; userPrincipalName?: string; displayName?: string }>(ctx.fetch, 'OneDrive', `${GRAPH}/me?$select=mail,userPrincipalName,displayName`, { headers: bearer(token) });
    // Touching the app root makes Microsoft create the app folder on first use.
    await requestJson<GraphItem>(ctx.fetch, 'OneDrive', `${APP_ROOT}?$select=id,name`, { headers: bearer(token) });
    return me.mail ?? me.userPrincipalName ?? me.displayName;
  }

  async uploadBackup(ctx: ProviderContext, fileName: string, data: Buffer): Promise<StoredBackup> {
    const token = await this.accessToken(ctx);
    const path = `${APP_ROOT}:/${encodeURIComponent(fileName)}`;
    if (data.length <= SIMPLE_LIMIT) {
      const item = await requestJson<GraphItem>(ctx.fetch, 'OneDrive upload', `${path}:/content`, {
        method: 'PUT',
        headers: { ...bearer(token), 'Content-Type': 'application/octet-stream' },
        body: data,
        timeoutMs: 300_000,
      });
      return toStored(item);
    }
    const session = await requestJson<{ uploadUrl?: string }>(ctx.fetch, 'OneDrive upload', `${path}:/createUploadSession`, {
      method: 'POST',
      headers: { ...bearer(token), 'Content-Type': 'application/json' },
      body: JSON.stringify({ item: { '@microsoft.graph.conflictBehavior': 'rename' } }),
    });
    if (!session.uploadUrl) throw new ProviderUnavailableError('OneDrive upload: no upload address was returned');
    let item: GraphItem | null = null;
    for (let start = 0; start < data.length; start += CHUNK) {
      const end = Math.min(start + CHUNK, data.length);
      // The upload URL is pre-authorised: sending the bearer token to it would be rejected.
      const response = await request(ctx.fetch, 'OneDrive upload', session.uploadUrl, {
        method: 'PUT',
        headers: { 'Content-Length': String(end - start), 'Content-Range': `bytes ${start}-${end - 1}/${data.length}` },
        body: data.subarray(start, end),
        timeoutMs: 300_000,
      });
      if (end === data.length) item = (await response.json()) as GraphItem;
    }
    if (!item) throw new ProviderUnavailableError('OneDrive upload did not finish');
    return toStored(item);
  }

  async listBackups(ctx: ProviderContext): Promise<StoredBackup[]> {
    const token = await this.accessToken(ctx);
    const found: StoredBackup[] = [];
    let url: string | undefined = `${APP_ROOT}/children?$select=id,name,size,lastModifiedDateTime,folder&$top=200`;
    while (url) {
      const page: { value?: GraphItem[]; '@odata.nextLink'?: string } = await requestJson(ctx.fetch, 'OneDrive', url, { headers: bearer(token) });
      for (const item of page.value ?? []) if (!item.folder && item.name.endsWith(BACKUP_FILE_EXTENSION)) found.push(toStored(item));
      url = page['@odata.nextLink'];
    }
    return found.sort((a, b) => (b.modifiedAt?.getTime() ?? 0) - (a.modifiedAt?.getTime() ?? 0));
  }

  async downloadBackup(ctx: ProviderContext, ref: string): Promise<Buffer> {
    const token = await this.accessToken(ctx);
    // Graph answers 302 to a pre-authorised download URL; fetch follows it and drops the bearer header across origins.
    const response = await request(ctx.fetch, 'OneDrive download', `${GRAPH}/me/drive/items/${encodeURIComponent(ref)}/content`, { headers: bearer(token), timeoutMs: 600_000 });
    return Buffer.from(await response.arrayBuffer());
  }

  async deleteBackup(ctx: ProviderContext, ref: string): Promise<void> {
    const token = await this.accessToken(ctx);
    await request(ctx.fetch, 'OneDrive delete', `${GRAPH}/me/drive/items/${encodeURIComponent(ref)}`, { method: 'DELETE', headers: bearer(token), okStatuses: [404] });
  }

  /** Microsoft has no public revoke call for a refresh token; the grant is removed by the owner at account.microsoft.com. */
  protected async revokeGrant(): Promise<void> {}
}

function toStored(item: GraphItem): StoredBackup {
  return { ref: item.id, name: item.name, sizeBytes: item.size ?? 0, modifiedAt: item.lastModifiedDateTime ? new Date(item.lastModifiedDateTime) : null };
}
