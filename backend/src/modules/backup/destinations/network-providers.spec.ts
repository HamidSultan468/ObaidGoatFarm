import { describe, expect, it } from 'vitest';
import { WebDavProvider } from './providers/webdav.provider.js';
import { S3Provider } from './providers/s3.provider.js';
import { bytes, fakeFetch, makeContext } from './provider-test-kit-spec.js';

const S3_CONFIG = { endpoint: 'https://acct123.r2.cloudflarestorage.com', region: 'auto', bucket: 'farm-backups', accessKeyId: 'AKIAEXAMPLE1234', secretAccessKey: 'SUPER-SECRET-KEY-VALUE', prefix: 'chawli/' };

const listXml = (keys: Array<[string, number, number?]>, next?: string) =>
  `<?xml version="1.0"?><ListBucketResult xmlns="http://s3.amazonaws.com/doc/2006-03-01/"><IsTruncated>${next ? 'true' : 'false'}</IsTruncated>${next ? `<NextContinuationToken>${next}</NextContinuationToken>` : ''}${keys
    .map(([k, size, day], i) => `<Contents><Key>${k}</Key><LastModified>2026-12-0${day ?? i + 1}T00:00:00.000Z</LastModified><Size>${size}</Size></Contents>`)
    .join('')}</ListBucketResult>`;

describe('S3 / R2', () => {
  const provider = new S3Provider();

  it('PUTs to a path-style R2 URL with a signed request and never leaks the secret key', async () => {
    const f = fakeFetch(() => new Response('', { status: 200 }));
    const ctx = makeContext({ ...S3_CONFIG }, f.fn);
    const stored = await provider.uploadBackup(ctx, 'a b.tsmbak', Buffer.from('hello'));
    expect(stored.ref).toBe('chawli/a b.tsmbak');
    const call = f.calls[0]!;
    expect(call.method).toBe('PUT');
    expect(call.url).toBe('https://acct123.r2.cloudflarestorage.com/farm-backups/chawli/a%20b.tsmbak');
    expect(call.headers.authorization).toMatch(/^AWS4-HMAC-SHA256 Credential=AKIAEXAMPLE1234\/20261210\/auto\/s3\/aws4_request/);
    expect(call.headers['x-amz-content-sha256']).toHaveLength(64);
    expect(JSON.stringify(call)).not.toContain('SUPER-SECRET-KEY-VALUE');
  });

  it('uses virtual-hosted Amazon S3 addressing when no endpoint is set', async () => {
    const f = fakeFetch(() => new Response('', { status: 200 }));
    await provider.uploadBackup(makeContext({ region: 'eu-west-1', bucket: 'my-farm', accessKeyId: 'AKIAEXAMPLE1234', secretAccessKey: 's', prefix: '', forcePathStyle: 'false' }, f.fn), 'x.tsmbak', Buffer.from('1'));
    expect(f.calls[0]!.url).toBe('https://my-farm.s3.eu-west-1.amazonaws.com/x.tsmbak');
  });

  it('lists across pages, keeps only .tsmbak files, newest first', async () => {
    const f = fakeFetch(
      (c) => (c.url.includes('continuation-token=T2') ? new Response(listXml([['chawli/c.tsmbak', 3, 9]]), { status: 200 }) : undefined),
      (c) => (c.url.includes('list-type=2') ? new Response(listXml([['chawli/a.tsmbak', 1], ['chawli/readme.txt', 2]], 'T2'), { status: 200 }) : undefined),
    );
    const list = await provider.listBackups(makeContext({ ...S3_CONFIG }, f.fn));
    expect(list.map((b) => b.name)).toEqual(['c.tsmbak', 'a.tsmbak']);
    expect(f.calls[0]!.url).toContain('prefix=chawli%2F');
    expect(f.calls).toHaveLength(2);
  });

  it('refuses a key outside the folder prefix', async () => {
    const ctx = makeContext({ ...S3_CONFIG }, fakeFetch().fn);
    await expect(provider.downloadBackup(ctx, 'other-prefix/x.tsmbak')).rejects.toThrow(/outside the backup folder/);
    await expect(provider.deleteBackup(ctx, 'chawli/../secrets')).rejects.toThrow(/outside the backup folder/);
  });

  it('turns provider answers into clear owner messages', async () => {
    const denied = fakeFetch(() => new Response('<Error><Code>SignatureDoesNotMatch</Code></Error>', { status: 403 }));
    await expect(provider.listBackups(makeContext({ ...S3_CONFIG }, denied.fn))).rejects.toThrow(/access was denied/);
    const down = fakeFetch(() => new Response('', { status: 503 }));
    await expect(provider.listBackups(makeContext({ ...S3_CONFIG }, down.fn))).rejects.toThrow(/busy or failing/);
    const redirect = fakeFetch(() => new Response('<Error><Code>PermanentRedirect</Code></Error>', { status: 301 }));
    await expect(provider.listBackups(makeContext({ ...S3_CONFIG }, redirect.fn))).rejects.toThrow(/PermanentRedirect/);
  });

  it('validates settings', () => {
    expect(provider.validateConfig({ ...S3_CONFIG, endpoint: 'ftp://x' }).errors.endpoint).toMatch(/https/);
    expect(provider.validateConfig({ ...S3_CONFIG, endpoint: 'https://user:pw@x.com' }).errors.endpoint).toMatch(/username/);
    expect(provider.validateConfig({ ...S3_CONFIG, bucket: 'UPPER_CASE' }).errors.bucket).toBeDefined();
    expect(provider.validateConfig({ ...S3_CONFIG, prefix: '../x' }).errors.prefix).toBeDefined();
    expect(provider.validateConfig(S3_CONFIG).valid).toBe(true);
  });
});

const propfind = (items: Array<{ href: string; size?: number; modified?: string; collection?: boolean }>) =>
  `<?xml version="1.0"?><d:multistatus xmlns:d="DAV:">${items
    .map(
      (i) =>
        `<d:response><d:href>${i.href}</d:href><d:propstat><d:prop>${i.collection ? '<d:resourcetype><d:collection/></d:resourcetype>' : '<d:resourcetype/>'}${i.size !== undefined ? `<d:getcontentlength>${i.size}</d:getcontentlength>` : ''}${i.modified ? `<d:getlastmodified>${i.modified}</d:getlastmodified>` : ''}</d:prop></d:propstat></d:response>`,
    )
    .join('')}</d:multistatus>`;

describe('WebDAV', () => {
  const provider = new WebDavProvider();
  const config = { url: 'https://nas.local:5006/', username: 'farm', password: 'p@ss:word', remotePath: 'Backups/Chawli' };

  it('creates each missing folder level, then uploads with Basic auth', async () => {
    const f = fakeFetch((c) => (c.method === 'MKCOL' ? new Response('', { status: c.url.endsWith('/Backups/') ? 405 : 201 }) : undefined), (c) => (c.method === 'PUT' ? new Response('', { status: 201 }) : undefined));
    await provider.uploadBackup(makeContext({ ...config }, f.fn), 'x.tsmbak', Buffer.from('abc'));
    expect(f.calls.map((c) => `${c.method} ${c.url}`)).toEqual([
      'MKCOL https://nas.local:5006/Backups/',
      'MKCOL https://nas.local:5006/Backups/Chawli/',
      'PUT https://nas.local:5006/Backups/Chawli/x.tsmbak',
    ]);
    expect(f.calls[2]!.headers.authorization).toBe(`Basic ${Buffer.from('farm:p@ss:word').toString('base64')}`);
  });

  it('lists files (skipping folders and other files), decodes names, 404 means empty', async () => {
    const f = fakeFetch(() =>
      new Response(
        propfind([
          { href: '/Backups/Chawli/', collection: true },
          { href: '/Backups/Chawli/a%20one.tsmbak', size: 10, modified: 'Mon, 07 Dec 2026 10:00:00 GMT' },
          { href: '/Backups/Chawli/b.tsmbak', size: 20, modified: 'Tue, 08 Dec 2026 10:00:00 GMT' },
          { href: '/Backups/Chawli/notes.txt', size: 1 },
        ]),
        { status: 207 },
      ),
    );
    const list = await provider.listBackups(makeContext({ ...config }, f.fn));
    expect(list.map((b) => [b.name, b.sizeBytes])).toEqual([['b.tsmbak', 20], ['a one.tsmbak', 10]]);
    expect(f.calls[0]!.headers.depth).toBe('1');
    const none = fakeFetch(() => new Response('', { status: 404 }));
    expect(await provider.listBackups(makeContext({ ...config }, none.fn))).toEqual([]);
  });

  it('downloads, deletes, and refuses path tricks in a file name', async () => {
    const f = fakeFetch((c) => (c.method === 'GET' ? bytes('DATA') : new Response(null, { status: 204 })));
    const ctx = makeContext({ ...config }, f.fn);
    expect((await provider.downloadBackup(ctx, 'x.tsmbak')).toString()).toBe('DATA');
    await provider.deleteBackup(ctx, 'x.tsmbak');
    await expect(provider.downloadBackup(ctx, '../../etc/passwd')).rejects.toThrow(/not valid/);
    await expect(provider.deleteBackup(ctx, 'a/b.tsmbak')).rejects.toThrow(/not valid/);
  });

  it('refuses addresses the network policy forbids (cloud metadata, loopback) before sending anything', async () => {
    const f = fakeFetch(() => new Response('', { status: 200 }));
    const { NetworkPolicy } = await import('./network-policy.js');
    const ctx = makeContext({ ...config, url: 'http://169.254.169.254/latest' }, f.fn, { network: new NetworkPolicy({ allowPrivate: true }) });
    await expect(provider.listBackups(ctx)).rejects.toThrow(/cannot be used/);
    expect(f.calls).toHaveLength(0);
  });

  it('validates the address and the folder', () => {
    expect(provider.validateConfig({ ...config, url: 'file:///etc' }).errors.url).toBeDefined();
    expect(provider.validateConfig({ ...config, remotePath: '../x' }).errors.remotePath).toBeDefined();
    expect(provider.validateConfig({ ...config, password: '' }).errors.password).toBeDefined();
    expect(provider.validateConfig(config).valid).toBe(true);
  });
});
