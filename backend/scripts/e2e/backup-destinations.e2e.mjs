// Live E2E for Feature 2 (cloud & universal backup destinations).
// Usage: node scripts/e2e/backup-destinations.e2e.mjs http://localhost:3000 ./storage
// Cloud providers (Google Drive / Dropbox / OneDrive) need real OAuth apps and are NOT exercised here;
// they are covered with mocked HTTP in backend unit tests. Here: the API contract, security rules,
// and a REAL end-to-end copy to / restore from a server folder.
import { existsSync, mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';

const BASE = process.argv[2] ?? 'http://localhost:3000';
const STORAGE = resolve(process.argv[3] ?? './storage');
const run = Date.now().toString(36);
let passed = 0;
const failures = [];

async function api(method, path, token, body) {
  const res = await fetch(BASE + path, {
    method,
    headers: { ...(body ? { 'content-type': 'application/json' } : {}), ...(token ? { authorization: `Bearer ${token}` } : {}) },
    body: body ? JSON.stringify(body) : undefined,
  });
  const raw = Buffer.from(await res.arrayBuffer());
  let json;
  try { json = JSON.parse(raw.toString()); } catch { json = raw.toString(); }
  return { status: res.status, body: json, headers: res.headers };
}
function check(name, condition, detail) {
  if (condition) { passed++; console.log('PASS', name); }
  else { failures.push(name); console.log('FAIL', name, JSON.stringify(detail)?.slice(0, 600)); }
}
async function login(email) {
  let r = await api('POST', '/auth/login', null, { email, password: 'TangentTest12345' });
  if (r.status >= 400) {
    await api('POST', '/auth/register', null, { email, password: 'TangentTest12345', fullName: email.split('@')[0] });
    r = await api('POST', '/auth/login', null, { email, password: 'TangentTest12345' });
  }
  return r.body.accessToken ?? r.body.tokens?.accessToken;
}

const owner = await login('owner@tangentsmart.test');
const admin = await login('admin@tangentsmart.test');
const intruder = await login('intruder@tangentsmart.test');
const ws = (await api('GET', '/workspaces', owner)).body.find((w) => w.name === 'Chawli Smart Farms');
const W = `/workspaces/${ws.id}`;
await api('POST', `${W}/members`, owner, { email: 'admin@tangentsmart.test', role: 'ADMIN' });

// --- Catalogue ------------------------------------------------------------------------------
const providers = await api('GET', `${W}/backup-destinations/providers`, owner);
const ids = (providers.body ?? []).map((p) => p.id).sort();
check('catalogue lists all 9 destination types', providers.status === 200 && ids.join() === 'DROPBOX,FTP,GOOGLE_DRIVE,LOCAL_FOLDER,ONEDRIVE,S3,SFTP,SMB,WEBDAV', ids);
const google = providers.body.find((p) => p.id === 'GOOGLE_DRIVE');
check('cloud sign-in shows as "not set up" with a reason when no OAuth app is configured', google.available === false && /administrator/.test(google.unavailableReason ?? ''), google);
check('no provider descriptor leaks a secret default', providers.body.every((p) => p.fields.every((f) => !f.secret || f.defaultValue === undefined)), 'defaults');
check('the intruder (not a member) is refused', (await api('GET', `${W}/backup-destinations`, intruder)).status === 403, null);

// --- Folder destination: configure, test, back up, restore ------------------------------------
const folder = join(STORAGE, 'external', `e2e-${run}`);
const outside = join(STORAGE, '..', `outside-${run}`);
const bad = await api('PUT', `${W}/backup-destinations/LOCAL_FOLDER`, owner, { config: { path: outside } });
check('a folder outside the allowed roots is refused with a clean 400 (not 500)', bad.status === 400, bad.body);
check('an ADMIN cannot change destination settings (OWNER only)', (await api('PUT', `${W}/backup-destinations/LOCAL_FOLDER`, admin, { config: { path: folder } })).status === 403, null);

const saved = await api('PUT', `${W}/backup-destinations/LOCAL_FOLDER`, owner, { label: 'USB drive', config: { path: folder } });
check('folder destination saved, status NOT_TESTED, settings returned', saved.status === 200 && saved.body.status === 'NOT_TESTED' && saved.body.config.path === folder, saved.body);
const destId = saved.body.id;
const tested = await api('POST', `${W}/backup-destinations/${destId}/test`, owner);
check('connection test does a real write/read/delete round trip', tested.status === 201 && tested.body.result.ok === true && tested.body.result.canWrite && tested.body.result.canRead && tested.body.destination.status === 'CONNECTED', tested.body);
check('the probe file was cleaned up', existsSync(folder) && readdirSync(folder).length === 0, existsSync(folder) ? readdirSync(folder) : 'no folder');

// A second, deliberately broken destination must NOT break the backup.
const broken = await api('PUT', `${W}/backup-destinations/S3`, owner, {
  config: { endpoint: 'http://127.0.0.1:9', region: 'auto', bucket: 'nope-bucket', accessKeyId: 'AKIAE2ETEST1234', secretAccessKey: 'e2e-secret-value-1234567' },
});
check('S3 destination saved; the secret key is never returned', broken.status === 200 && !JSON.stringify(broken.body).includes('e2e-secret-value') && broken.body.secretsSet.includes('secretAccessKey'), broken.body);
const brokenTest = await api('POST', `${W}/backup-destinations/${broken.body.id}/test`, owner);
check('a forbidden address (this server itself) fails the test with a message, not a 500', brokenTest.status === 201 && brokenTest.body.result.ok === false && /cannot be used/.test(brokenTest.body.result.message), brokenTest.body);

const created = await api('POST', `${W}/backups`, owner);
check('backup still COMPLETES while one destination fails', created.status === 201 && created.body.status === 'COMPLETED', created.body);
const outcomes = created.body.destinations ?? [];
check('the folder copy succeeded and the broken S3 copy is reported as failed', outcomes.some((o) => o.ok) && outcomes.some((o) => !o.ok), outcomes);
const files = existsSync(folder) ? readdirSync(folder).filter((n) => n.endsWith('.tsmbak')) : [];
check('exactly one encrypted .tsmbak file was written to the folder', files.length === 1, files);
const onServer = readFileSync(join(STORAGE, 'backups', ws.id, `${created.body.id}.tsmbak`));
const onFolder = files[0] ? readFileSync(join(folder, files[0])) : Buffer.alloc(0);
check('the folder copy is byte-identical to the server copy and encrypted (TSMB)', onFolder.equals(onServer) && onFolder.subarray(0, 4).toString() === 'TSMB', { a: onFolder.length, b: onServer.length });

const listed = await api('GET', `${W}/backups`, owner);
const row = listed.body.find((b) => b.id === created.body.id);
check('backup list shows where each backup was copied', row.copies.length === 2 && row.copies.some((c) => c.status === 'UPLOADED') && row.copies.some((c) => c.status === 'FAILED'), row?.copies);
check('failed copy details never contain the secret key', !JSON.stringify(listed.body).includes('e2e-secret-value'), null);

const remote = await api('GET', `${W}/backup-destinations/${destId}/backups`, owner);
check('listing the destination shows the backup file', remote.status === 200 && remote.body.length === 1 && remote.body[0].name === files[0], remote.body);

// restore from the destination (into a NEW workspace)
const before = (await api('GET', '/workspaces', owner)).body.length;
const restored = await api('POST', `${W}/backup-destinations/${destId}/restore`, owner, { ref: remote.body[0].ref });
check('restore from the destination creates a new workspace and leaves the original alone', restored.status === 201 && restored.body.workspace?.name?.includes('restored') && (await api('GET', '/workspaces', owner)).body.length === before + 1, restored.body);
check('an ADMIN cannot restore', (await api('POST', `${W}/backup-destinations/${destId}/restore`, admin, { ref: remote.body[0].ref })).status === 403, null);
check('a path-traversal ref is refused', (await api('POST', `${W}/backup-destinations/${destId}/restore`, owner, { ref: '../../etc/passwd' })).status === 400, null);

// a damaged copy is refused before anything is restored
const damaged = Buffer.from(onFolder);
damaged[damaged.length - 5] ^= 0xff;
writeFileSync(join(folder, files[0]), damaged);
const refused = await api('POST', `${W}/backup-destinations/${destId}/restore`, owner, { ref: files[0] });
check('a tampered copy is refused with a clean 400 and nothing is restored', refused.status === 400 && (await api('GET', '/workspaces', owner)).body.length === before + 1, refused.body);

// retry upload of an existing backup to the folder
rmSync(join(folder, files[0]), { force: true });
const retry = await api('POST', `${W}/backup-destinations/${destId}/upload/${created.body.id}`, owner);
check('re-sending an existing backup to a destination works', retry.status === 201 && retry.body.ok === true && existsSync(join(folder, files[0])), retry.body);

// --- OAuth / network edge cases -------------------------------------------------------------------
const oauth = await api('POST', `${W}/backup-destinations/GOOGLE_DRIVE/oauth/start`, owner);
check('starting a Google sign-in without an OAuth app gives a clean 400', oauth.status === 400 && /administrator/.test(JSON.stringify(oauth.body)), oauth.body);
const cb = await api('GET', '/backup-oauth/callback?code=x&state=forged');
check('the public OAuth callback rejects a forged state with an HTML page, not a stack trace', cb.status === 200 && String(cb.body).includes('Not connected') && !String(cb.body).includes('at '), String(cb.body).slice(0, 300));
check('callback page is not cacheable and has a locked-down CSP', cb.headers.get('cache-control') === 'no-store' && /default-src 'none'/.test(cb.headers.get('content-security-policy') ?? ''), [...cb.headers.entries()]);
const dav = await api('PUT', `${W}/backup-destinations/WEBDAV`, owner, { config: { url: 'http://169.254.169.254/latest/meta-data', username: 'u', password: 'p' } });
const davTest = await api('POST', `${W}/backup-destinations/${dav.body.id}/test`, owner);
check('cloud-metadata address is refused (SSRF guard)', davTest.body.result?.ok === false && /cannot be used/.test(davTest.body.result.message), davTest.body);
const sftp = await api('PUT', `${W}/backup-destinations/SFTP`, owner, { config: { host: '192.168.1.50', username: 'u', password: 'p' } });
const sftpTest = await api('POST', `${W}/backup-destinations/${sftp.body.id}/test`, owner);
check('SFTP without the optional ssh2 package says exactly what to install (no 500)', sftpTest.status === 201 && sftpTest.body.result.ok === false && /npm install ssh2/.test(sftpTest.body.result.message), sftpTest.body);

// --- Clean up ----------------------------------------------------------------------------------------
for (const id of [destId, broken.body.id, dav.body.id, sftp.body.id]) {
  const gone = await api('DELETE', `${W}/backup-destinations/${id}`, owner);
  check(`disconnect ${id.slice(0, 8)}`, gone.status === 200 && gone.body.disconnected === true, gone.body);
}
check('no destinations remain', (await api('GET', `${W}/backup-destinations`, owner)).body.length === 0, null);
rmSync(folder, { recursive: true, force: true });

console.log(`\n${passed} passed, ${failures.length} failed`);
if (failures.length) { console.log('FAILED:', failures); process.exit(1); }
