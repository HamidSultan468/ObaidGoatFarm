import type { NetworkPolicy } from './network-policy.js';

/** How the owner proves access: browser sign-in (OAuth), keys, or a path on a machine the server can reach. */
export type ProviderKind = 'OAUTH_CLOUD' | 'OBJECT_STORE' | 'NETWORK' | 'LOCAL';

export type ProviderFieldType = 'text' | 'password' | 'number' | 'boolean' | 'url' | 'select';

/** One setting a provider needs. The app builds its form from these, so a new provider needs no new app code. */
export interface ProviderField {
  key: string;
  /** English label; the app translates the ones it knows and falls back to this. */
  label: string;
  type: ProviderFieldType;
  required: boolean;
  /** Secret values are encrypted at rest, never returned by the API, and a blank value on edit means "keep". */
  secret: boolean;
  placeholder?: string;
  defaultValue?: string;
  options?: string[];
  help?: string;
}

export interface ProviderDescriptor {
  id: string;
  label: string;
  kind: ProviderKind;
  description: string;
  /** Needs a browser sign-in (OAuth) instead of typed credentials. */
  oauth: boolean;
  fields: ProviderField[];
  /** False when the server administrator has not enabled it (e.g. missing OAuth client id). */
  available: boolean;
  unavailableReason?: string;
}

/** One backup file found at a destination. `ref` is the provider's own handle (file id / key / path). */
export interface StoredBackup {
  ref: string;
  name: string;
  sizeBytes: number;
  modifiedAt: Date | null;
}

export interface ConnectionTestResult {
  ok: boolean;
  message: string;
  /** Who is signed in / which bucket — shown to the owner, never secret. */
  accountLabel?: string;
  canWrite?: boolean;
  canRead?: boolean;
  latencyMs?: number;
}

export interface ConfigValidation {
  valid: boolean;
  /** Field key → English message. */
  errors: Record<string, string>;
  /** Trimmed values for the descriptor's own fields only (unknown keys dropped). */
  normalized: Record<string, string>;
}

/** Everything a provider needs for one call. Built per request from the stored (decrypted) settings. */
export interface ProviderContext {
  /** Descriptor fields + internal state (OAuth tokens, resolved folder id). Providers must never log it. */
  config: Record<string, string>;
  fetch: typeof fetch;
  network: NetworkPolicy;
  /** OAuth client credentials from environment variables; null when not configured. */
  oauthClient: { clientId: string; clientSecret?: string; tenant?: string } | null;
  /** Saves changed internal state (a refreshed access token, a resolved folder id). */
  persist(patch: Record<string, string>): Promise<void>;
  now(): Date;
}

export interface OAuthStartInput {
  clientId: string;
  redirectUri: string;
  state: string;
  codeChallenge: string;
  tenant?: string;
}

export interface OAuthTokens {
  accessToken: string;
  refreshToken?: string;
  expiresAt: Date;
}

/**
 * The one interface every online or offline backup target implements, so a
 * target can be registered, configured, tested and used the same way.
 * Backup files are ALREADY encrypted (.tsmbak, AES-256-GCM) before a provider
 * sees them, so no provider ever handles plaintext farm data.
 */
export interface BackupStorageProvider {
  readonly id: string;
  describe(): ProviderDescriptor;
  /** Pure check of the typed settings (no network). */
  validateConfig(config: Record<string, string>): ConfigValidation;
  /** A real round trip: sign in / reach the host, then write, read back and delete a tiny probe. */
  testConnection(ctx: ProviderContext): Promise<ConnectionTestResult>;
  uploadBackup(ctx: ProviderContext, fileName: string, data: Buffer): Promise<StoredBackup>;
  /** Newest first. */
  listBackups(ctx: ProviderContext): Promise<StoredBackup[]>;
  downloadBackup(ctx: ProviderContext, ref: string): Promise<Buffer>;
  /** Download + integrity checks (.tsmbak header, optional SHA-256); the result goes to the normal restore path. */
  restoreBackup(ctx: ProviderContext, ref: string, expectedSha256?: string | null): Promise<Buffer>;
  deleteBackup(ctx: ProviderContext, ref: string): Promise<void>;
  /** OAuth providers only. */
  readonly oauth?: OAuthSupport;
}

export interface OAuthSupport {
  buildAuthorizeUrl(input: OAuthStartInput): string;
  exchangeCode(ctx: ProviderContext, code: string, codeVerifier: string, redirectUri: string): Promise<OAuthTokens>;
  /** Best-effort: tell the provider to forget the grant. */
  revoke(ctx: ProviderContext): Promise<void>;
}

/** Name of every file this app writes, and the extension used to recognise them in a listing. */
export const BACKUP_FILE_EXTENSION = '.tsmbak';

export function backupFileName(workspaceId: string, backupId: string, at: Date): string {
  const stamp = at.toISOString().replace(/[-:]/g, '').replace(/\.\d+Z$/, 'Z');
  return `chawli-${workspaceId.slice(0, 8)}-${stamp}-${backupId.slice(0, 8)}${BACKUP_FILE_EXTENSION}`;
}
