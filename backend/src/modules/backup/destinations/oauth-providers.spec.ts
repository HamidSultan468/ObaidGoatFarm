import { describe, expect, it } from 'vitest';
import { ProviderAuthError } from './provider-errors.js';
import { DropboxProvider } from './providers/dropbox.provider.js';
import { GoogleDriveProvider, GOOGLE_DRIVE_FOLDER_NAME } from './providers/google-drive.provider.js';
import { OneDriveProvider } from './providers/onedrive.provider.js';
import { bytes, fakeFetch, json, makeContext } from './provider-test-kit-spec.js';

const FUTURE = '2026-12-10T12:00:00.000Z';
const PAST = '2026-12-10T08:00:00.000Z';
const signedIn = (extra: Record<string, string> = {}) => ({ accessToken: 'at-1', refreshToken: 'rt-1', expiresAt: FUTURE, ...extra });

describe('Google Drive', () => {
  const provider = new GoogleDriveProvider();

  it('builds a sign-in URL with the narrow drive.file scope, offline access and PKCE', () => {
    const url = new URL(provider.oauth.buildAuthorizeUrl({ clientId: 'cid', redirectUri: 'https://api.example.com/backup-oauth/callback', state: 'st', codeChallenge: 'chal' }));
    expect(url.origin + url.pathname).toBe('https://accounts.google.com/o/oauth2/v2/auth');
    expect(url.searchParams.get('scope')).toContain('https://www.googleapis.com/auth/drive.file');
    expect(url.searchParams.get('scope')).not.toContain('auth/drive ');
    expect(url.searchParams.get('access_type')).toBe('offline');
    expect(url.searchParams.get('code_challenge_method')).toBe('S256');
    expect(url.searchParams.get('state')).toBe('st');
    expect(url.searchParams.get('client_secret')).toBeNull();
  });

  it('exchanges the code and demands a refresh token (otherwise the connection would die in an hour)', async () => {
    const ok = fakeFetch(() => json({ access_token: 'a', refresh_token: 'r', expires_in: 3600 }));
    const tokens = await provider.oauth.exchangeCode(makeContext({}, ok.fn), 'code-1', 'verifier-1', 'https://x/cb');
    expect(tokens.refreshToken).toBe('r');
    expect(tokens.expiresAt.toISOString()).toBe('2026-12-10T11:00:00.000Z');
    const body = new URLSearchParams(String(ok.calls[0]!.body));
    expect(body.get('grant_type')).toBe('authorization_code');
    expect(body.get('code_verifier')).toBe('verifier-1');
    expect(body.get('client_secret')).toBe('client-secret');

    const noRefresh = fakeFetch(() => json({ access_token: 'a', expires_in: 3600 }));
    await expect(provider.oauth.exchangeCode(makeContext({}, noRefresh.fn), 'c', 'v', 'u')).rejects.toBeInstanceOf(ProviderAuthError);
  });

  it('refreshes an expired token once, saves it, and reuses it', async () => {
    const f = fakeFetch(
      (c) => (c.url.startsWith('https://oauth2.googleapis.com/token') ? json({ access_token: 'at-2', expires_in: 3600 }) : undefined),
      (c) => (c.url.includes('/files/F1?fields=id,trashed') ? json({ id: 'F1', trashed: false }) : undefined),
      (c) => (c.url.includes('in+parents') ? json({ files: [] }) : undefined),
    );
    const ctx = makeContext({ accessToken: 'at-old', refreshToken: 'rt-1', expiresAt: PAST, folderId: 'F1' }, f.fn);
    await provider.listBackups(ctx);
    await provider.listBackups(ctx);
    const refreshes = f.calls.filter((c) => c.url.startsWith('https://oauth2.googleapis.com/token'));
    expect(refreshes).toHaveLength(1);
    expect(new URLSearchParams(String(refreshes[0]!.body)).get('grant_type')).toBe('refresh_token');
    expect(ctx.saved[0]).toMatchObject({ accessToken: 'at-2' });
    expect(f.calls.at(-1)!.headers.authorization).toBe('Bearer at-2');
  });

  it('asks the owner to reconnect when Google says the grant is gone (invalid_grant)', async () => {
    const f = fakeFetch(() => json({ error: 'invalid_grant' }, 400));
    const ctx = makeContext({ accessToken: 'x', refreshToken: 'rt-1', expiresAt: PAST }, f.fn);
    await expect(provider.listBackups(ctx)).rejects.toThrow(/Connect this destination again/);
  });

  it('creates the "CHAWLI SMART FARMS Backups" folder once, then uploads into it (resumable)', async () => {
    const f = fakeFetch(
      (c) => (c.url.includes('/about') ? json({ user: { emailAddress: 'farm@example.com' } }) : undefined),
      (c) => (c.method === 'GET' && c.url.includes('/files?q=') ? json({ files: [] }) : undefined),
      (c) => (c.method === 'POST' && c.url.endsWith('/files?fields=id') ? json({ id: 'FOLDER1' }) : undefined),
      (c) => (c.url.includes('/files/FOLDER1?fields=id,trashed') ? json({ id: 'FOLDER1', trashed: false }) : undefined),
      (c) => (c.url.includes('uploadType=resumable') ? new Response('', { status: 200, headers: { Location: 'https://upload.example/session1' } }) : undefined),
      (c) => (c.url === 'https://upload.example/session1' ? json({ id: 'FILE1', name: 'x.tsmbak', size: '5', modifiedTime: '2026-12-10T10:00:00Z' }) : undefined),
    );
    const ctx = makeContext(signedIn(), f.fn);
    const label = await (provider as unknown as { connect(c: unknown): Promise<string | undefined> }).connect(ctx);
    expect(label).toBe('farm@example.com');
    const created = f.calls.find((c) => c.method === 'POST' && c.url.endsWith('/files?fields=id'))!;
    expect(JSON.parse(String(created.body))).toMatchObject({ name: GOOGLE_DRIVE_FOLDER_NAME, mimeType: 'application/vnd.google-apps.folder' });
    expect(ctx.config.folderId).toBe('FOLDER1');

    const stored = await provider.uploadBackup(ctx, 'x.tsmbak', Buffer.from('hello'));
    expect(stored).toMatchObject({ ref: 'FILE1', name: 'x.tsmbak', sizeBytes: 5 });
    const start = f.calls.find((c) => c.url.includes('uploadType=resumable'))!;
    expect(JSON.parse(String(start.body)).parents).toEqual(['FOLDER1']);
    const put = f.calls.find((c) => c.url === 'https://upload.example/session1')!;
    expect(Buffer.from(put.body as Buffer).toString()).toBe('hello');
    expect(put.headers.authorization).toBeUndefined();
  });

  it('re-creates the folder when the owner deleted it, lists only .tsmbak files, downloads and deletes', async () => {
    const f = fakeFetch(
      (c) => (c.url.includes('/files/OLD?fields=id,trashed') ? json({ id: 'OLD', trashed: true }) : undefined),
      (c) => (c.url.includes('name+%3D') ? json({ files: [{ id: 'NEW' }] }) : undefined),
      (c) => (c.url.includes('in+parents') ? json({ files: [{ id: 'a', name: 'one.tsmbak', size: '10', modifiedTime: '2026-12-09T00:00:00Z' }, { id: 'b', name: 'notes.txt' }] }) : undefined),
      (c) => (c.url.includes('/files/a?alt=media') ? bytes('FILEDATA') : undefined),
      (c) => (c.method === 'DELETE' ? new Response('', { status: 404 }) : undefined),
    );
    const ctx = makeContext(signedIn({ folderId: 'OLD' }), f.fn);
    const list = await provider.listBackups(ctx);
    expect(list.map((b) => b.name)).toEqual(['one.tsmbak']);
    expect(ctx.config.folderId).toBe('NEW');
    expect((await provider.downloadBackup(ctx, 'a')).toString()).toBe('FILEDATA');
    await expect(provider.deleteBackup(ctx, 'gone')).resolves.toBeUndefined();
  });

  it('disconnect revokes the grant at Google', async () => {
    const f = fakeFetch(() => new Response('', { status: 200 }));
    await provider.oauth.revoke(makeContext(signedIn(), f.fn));
    expect(f.calls[0]!.url).toBe('https://oauth2.googleapis.com/revoke');
    expect(String(f.calls[0]!.body)).toContain('token=rt-1');
  });
});

describe('Dropbox', () => {
  const provider = new DropboxProvider();

  it('asks for offline access and only the file scopes', () => {
    const url = new URL(provider.oauth.buildAuthorizeUrl({ clientId: 'k', redirectUri: 'https://x/cb', state: 's', codeChallenge: 'c' }));
    expect(url.searchParams.get('token_access_type')).toBe('offline');
    expect(url.searchParams.get('scope')).toBe('files.content.write files.content.read account_info.read');
  });

  it('uploads with an ASCII-safe API argument, lists with paging, and treats a missing folder as empty', async () => {
    const f = fakeFetch(
      (c) => (c.url.endsWith('/files/create_folder_v2') ? new Response('{}', { status: 409 }) : undefined),
      (c) => (c.url.endsWith('/files/upload') ? json({ '.tag': 'file', name: 'x.tsmbak', path_display: '/CHAWLI SMART FARMS Backups/x.tsmbak', size: 3, server_modified: '2026-12-10T10:00:00Z' }) : undefined),
      (c) => (c.url.endsWith('/files/list_folder') ? json({ entries: [{ '.tag': 'file', name: 'a.tsmbak', path_display: '/CHAWLI SMART FARMS Backups/a.tsmbak', size: 5, server_modified: '2026-12-01T00:00:00Z' }], cursor: 'c1', has_more: true }) : undefined),
      (c) => (c.url.endsWith('/files/list_folder/continue') ? json({ entries: [{ '.tag': 'folder', name: 'sub' }, { '.tag': 'file', name: 'b.tsmbak', path_display: '/CHAWLI SMART FARMS Backups/b.tsmbak', size: 6, server_modified: '2026-12-05T00:00:00Z' }], cursor: 'c2', has_more: false }) : undefined),
    );
    const ctx = makeContext(signedIn(), f.fn);
    const stored = await provider.uploadBackup(ctx, 'x.tsmbak', Buffer.from('abc'));
    expect(stored.ref).toBe('/CHAWLI SMART FARMS Backups/x.tsmbak');
    const upload = f.calls.find((c) => c.url.endsWith('/files/upload'))!;
    expect(JSON.parse(upload.headers['dropbox-api-arg']!)).toMatchObject({ path: '/CHAWLI SMART FARMS Backups/x.tsmbak', mode: 'add' });
    expect((await provider.listBackups(ctx)).map((b) => b.name)).toEqual(['b.tsmbak', 'a.tsmbak']);

    const empty = fakeFetch(() => new Response('{"error_summary":"path/not_found/"}', { status: 409 }));
    expect(await provider.listBackups(makeContext(signedIn(), empty.fn))).toEqual([]);
  });

  it('refuses a file outside the configured folder and rejects a folder with ..', async () => {
    const ctx = makeContext(signedIn({ folder: '/Backups' }), fakeFetch().fn);
    await expect(provider.downloadBackup(ctx, '/Other/secret.tsmbak')).rejects.toThrow(/outside the backup folder/);
    await expect(provider.downloadBackup(ctx, '/Backups/../Other/x.tsmbak')).rejects.toThrow(/outside the backup folder/);
    expect(provider.validateConfig({ folder: '/a/../b' }).errors.folder).toBeDefined();
    expect(provider.validateConfig({ folder: 'no-slash' }).errors.folder).toBeDefined();
  });

  it('uploads a file over 100 MB in a session (start, append, finish)', async () => {
    const f = fakeFetch(
      (c) => (c.url.endsWith('/create_folder_v2') ? json({}) : undefined),
      (c) => (c.url.endsWith('/upload_session/start') ? json({ session_id: 'S1' }) : undefined),
      (c) => (c.url.endsWith('/upload_session/append_v2') ? new Response('', { status: 200 }) : undefined),
      (c) => (c.url.endsWith('/upload_session/finish') ? json({ '.tag': 'file', name: 'big.tsmbak', path_display: '/CHAWLI SMART FARMS Backups/big.tsmbak', size: 101 * 1024 * 1024 }) : undefined),
    );
    const data = Buffer.alloc(101 * 1024 * 1024);
    await provider.uploadBackup(makeContext(signedIn(), f.fn), 'big.tsmbak', data);
    const steps = f.calls.map((c) => c.url.split('/').pop());
    expect(steps).toEqual(['create_folder_v2', 'start', 'append_v2', 'append_v2', 'finish']);
    const sizes = f.calls.filter((c) => c.url.includes('upload_session')).map((c) => (c.body as Buffer).length);
    expect(sizes.reduce((a, b) => a + b, 0)).toBe(data.length);
  });
});

describe('OneDrive', () => {
  const provider = new OneDriveProvider();

  it('uses the tenant in the sign-in URL and asks only for the app folder scope', () => {
    const url = new URL(provider.oauth.buildAuthorizeUrl({ clientId: 'cid', redirectUri: 'https://x/cb', state: 's', codeChallenge: 'c', tenant: 'contoso' }));
    expect(url.pathname).toBe('/contoso/oauth2/v2.0/authorize');
    expect(url.searchParams.get('scope')).toBe('offline_access User.Read Files.ReadWrite.AppFolder');
  });

  it('uploads small files with a simple PUT, lists across pages, downloads and deletes', async () => {
    const f = fakeFetch(
      (c) => (c.method === 'PUT' && c.url.endsWith(':/content') ? json({ id: 'ID1', name: 'x.tsmbak', size: 3, lastModifiedDateTime: '2026-12-10T10:00:00Z' }) : undefined),
      (c) => (c.url.includes('/children?') ? json({ value: [{ id: '1', name: 'a.tsmbak', size: 1, lastModifiedDateTime: '2026-12-01T00:00:00Z' }, { id: 'f', name: 'dir', folder: {} }], '@odata.nextLink': 'https://graph.microsoft.com/v1.0/next' }) : undefined),
      (c) => (c.url.endsWith('/v1.0/next') ? json({ value: [{ id: '2', name: 'b.tsmbak', size: 2, lastModifiedDateTime: '2026-12-08T00:00:00Z' }] }) : undefined),
      (c) => (c.url.endsWith('/items/ID1/content') ? bytes('DATA') : undefined),
      (c) => (c.method === 'DELETE' ? new Response(null, { status: 204 }) : undefined),
    );
    const ctx = makeContext(signedIn(), f.fn);
    expect((await provider.uploadBackup(ctx, 'x.tsmbak', Buffer.from('abc'))).ref).toBe('ID1');
    expect(f.calls[0]!.url).toBe('https://graph.microsoft.com/v1.0/me/drive/special/approot:/x.tsmbak:/content');
    expect((await provider.listBackups(ctx)).map((b) => b.name)).toEqual(['b.tsmbak', 'a.tsmbak']);
    expect((await provider.downloadBackup(ctx, 'ID1')).toString()).toBe('DATA');
    await provider.deleteBackup(ctx, 'ID1');
  });

  it('uploads files over 4 MB through an upload session, without sending the token to the upload URL', async () => {
    const f = fakeFetch(
      (c) => (c.url.endsWith(':/createUploadSession') ? json({ uploadUrl: 'https://upload.live.example/s1' }) : undefined),
      (c) => (c.url === 'https://upload.live.example/s1' ? json({ id: 'BIG', name: 'big.tsmbak', size: 4 * 1024 * 1024 + 10 }) : undefined),
    );
    const data = Buffer.alloc(4 * 1024 * 1024 + 10, 1);
    const stored = await provider.uploadBackup(makeContext(signedIn(), f.fn), 'big.tsmbak', data);
    expect(stored.ref).toBe('BIG');
    const put = f.calls.at(-1)!;
    expect(put.headers['content-range']).toBe(`bytes 0-${data.length - 1}/${data.length}`);
    expect(put.headers.authorization).toBeUndefined();
  });

  it('maps a rejected login to a reconnect request', async () => {
    const f = fakeFetch(() => json({ error: { code: 'InvalidAuthenticationToken' } }, 401));
    await expect(provider.listBackups(makeContext(signedIn(), f.fn))).rejects.toBeInstanceOf(ProviderAuthError);
  });
});
