import { isAbsolute, resolve } from 'node:path';

export interface OAuthClient {
  clientId: string;
  clientSecret?: string;
  tenant?: string;
}

/** Server-administrator settings for backup destinations. Everything comes from environment variables; nothing is hardcoded. */
export interface DestinationsConfig {
  /** Public base URL of this backend, e.g. https://api.example.com — the OAuth redirect is `<base>/backup-oauth/callback`. */
  oauthRedirectBase: string | null;
  /** Allow LAN / NAS addresses (10.x, 172.16-31.x, 192.168.x). */
  allowPrivateHosts: boolean;
  /** Folders on THIS server a "Server folder" destination may write into. */
  localRoots: string[];
  /** Hosts a Windows "SMB share" destination may use. Empty = SMB off. */
  smbHosts: string[];
  /** OAuth apps, by provider id. A provider without an entry shows as "not set up by the administrator". */
  oauthClients: Record<string, OAuthClient>;
}

const list = (value: string | undefined): string[] =>
  (value ?? '')
    .split(/[;,]/)
    .map((v) => v.trim())
    .filter(Boolean);

export function destinationsConfigFromEnv(env: NodeJS.ProcessEnv, storageDir: string, nodeEnv: string): DestinationsConfig {
  const base = isAbsolute(storageDir) ? storageDir : resolve(process.cwd(), storageDir);
  const clients: Record<string, OAuthClient> = {};
  if (env.GOOGLE_OAUTH_CLIENT_ID) clients.GOOGLE_DRIVE = { clientId: env.GOOGLE_OAUTH_CLIENT_ID, clientSecret: env.GOOGLE_OAUTH_CLIENT_SECRET || undefined };
  if (env.DROPBOX_APP_KEY) clients.DROPBOX = { clientId: env.DROPBOX_APP_KEY, clientSecret: env.DROPBOX_APP_SECRET || undefined };
  if (env.MICROSOFT_OAUTH_CLIENT_ID) {
    clients.ONEDRIVE = { clientId: env.MICROSOFT_OAUTH_CLIENT_ID, clientSecret: env.MICROSOFT_OAUTH_CLIENT_SECRET || undefined, tenant: env.MICROSOFT_OAUTH_TENANT || 'common' };
  }
  return {
    oauthRedirectBase: env.BACKUP_OAUTH_REDIRECT_BASE?.replace(/\/+$/, '') || null,
    allowPrivateHosts: env.BACKUP_ALLOW_PRIVATE_HOSTS ? env.BACKUP_ALLOW_PRIVATE_HOSTS === 'true' : nodeEnv !== 'production',
    localRoots: list(env.BACKUP_LOCAL_ROOTS).length > 0 ? list(env.BACKUP_LOCAL_ROOTS).map((p) => resolve(p)) : [resolve(base, 'external')],
    smbHosts: list(env.BACKUP_SMB_HOSTS).map((h) => h.toLowerCase()),
    oauthClients: clients,
  };
}
