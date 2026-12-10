import { createHash, randomBytes } from 'node:crypto';
import { request } from './http.js';
import { ProviderAuthError, ProviderConfigError, ProviderError, ProviderUnavailableError } from './provider-errors.js';
import type {
  BackupStorageProvider,
  ConfigValidation,
  ConnectionTestResult,
  OAuthStartInput,
  OAuthSupport,
  OAuthTokens,
  ProviderContext,
  ProviderDescriptor,
  StoredBackup,
} from './provider.types.js';

/** First four bytes of every backup this app writes (see backup-cipher.ts). */
const BACKUP_MAGIC = 'TSMB';

/**
 * Shared behaviour: settings validation driven by the descriptor, the
 * "download + verify" restore step, and a real write/read/delete probe for
 * "Test connection". A provider only implements the five storage calls.
 */
export abstract class BaseBackupProvider implements BackupStorageProvider {
  abstract readonly id: string;
  abstract describe(): ProviderDescriptor;
  abstract uploadBackup(ctx: ProviderContext, fileName: string, data: Buffer): Promise<StoredBackup>;
  abstract listBackups(ctx: ProviderContext): Promise<StoredBackup[]>;
  abstract downloadBackup(ctx: ProviderContext, ref: string): Promise<Buffer>;
  abstract deleteBackup(ctx: ProviderContext, ref: string): Promise<void>;
  /** Reach the service and prove the login works; returns who/what is connected. Throws a ProviderError otherwise. */
  protected abstract connect(ctx: ProviderContext): Promise<string | undefined>;

  validateConfig(config: Record<string, string>): ConfigValidation {
    const descriptor = this.describe();
    const errors: Record<string, string> = {};
    const normalized: Record<string, string> = {};
    for (const field of descriptor.fields) {
      const raw = (config[field.key] ?? '').toString().trim();
      const value = raw === '' && field.defaultValue !== undefined ? field.defaultValue : raw;
      if (value === '') {
        if (field.required) errors[field.key] = `${field.label} is required`;
        continue;
      }
      if (value.length > 2000) {
        errors[field.key] = `${field.label} is too long`;
        continue;
      }
      if (field.type === 'number') {
        const n = Number(value);
        if (!Number.isInteger(n) || n < 1 || n > 65535) {
          errors[field.key] = `${field.label} must be a whole number between 1 and 65535`;
          continue;
        }
      }
      if (field.type === 'boolean' && value !== 'true' && value !== 'false') {
        errors[field.key] = `${field.label} must be on or off`;
        continue;
      }
      if (field.type === 'select' && field.options && !field.options.includes(value)) {
        errors[field.key] = `${field.label} must be one of: ${field.options.join(', ')}`;
        continue;
      }
      normalized[field.key] = value;
    }
    this.validateExtra(normalized, errors);
    return { valid: Object.keys(errors).length === 0, errors, normalized };
  }

  /** Provider-specific rules (a URL must be https, a path must not contain "..."). */
  protected validateExtra(_normalized: Record<string, string>, _errors: Record<string, string>): void {}

  async testConnection(ctx: ProviderContext): Promise<ConnectionTestResult> {
    const started = Date.now();
    let accountLabel: string | undefined;
    try {
      accountLabel = await this.connect(ctx);
    } catch (error) {
      return { ok: false, message: this.messageOf(error), canRead: false, canWrite: false };
    }
    // Real round trip with a tiny probe file, so "connected" means "backups will actually work".
    const probeName = `chawli-connection-test-${randomBytes(4).toString('hex')}.tmp`;
    const probe = Buffer.from(`${BACKUP_MAGIC} connection test ${new Date().toISOString()}`);
    let uploaded: StoredBackup | null = null;
    try {
      uploaded = await this.uploadBackup(ctx, probeName, probe);
    } catch (error) {
      return { ok: false, message: `Connected, but writing a file failed: ${this.messageOf(error)}`, accountLabel, canRead: true, canWrite: false };
    }
    try {
      const back = await this.downloadBackup(ctx, uploaded.ref);
      if (!back.equals(probe)) {
        return { ok: false, message: 'Connected, but the file read back was different from the file written', accountLabel, canRead: false, canWrite: true };
      }
    } catch (error) {
      return { ok: false, message: `Connected, but reading the file back failed: ${this.messageOf(error)}`, accountLabel, canRead: false, canWrite: true };
    } finally {
      await this.deleteBackup(ctx, uploaded.ref).catch(() => undefined);
    }
    return { ok: true, message: 'Connected. A test file was written, read back and removed.', accountLabel, canRead: true, canWrite: true, latencyMs: Date.now() - started };
  }

  async restoreBackup(ctx: ProviderContext, ref: string, expectedSha256?: string | null): Promise<Buffer> {
    const file = await this.downloadBackup(ctx, ref);
    verifyBackupFile(file, expectedSha256);
    return file;
  }

  protected messageOf(error: unknown): string {
    return error instanceof ProviderError ? error.message : `Unexpected problem: ${(error as Error).message}`;
  }
}

/** Throws when [file] is not an intact backup of this app (wrong magic) or does not match a known checksum. */
export function verifyBackupFile(file: Buffer, expectedSha256?: string | null): void {
  if (file.length < 40 || file.subarray(0, 4).toString('ascii') !== BACKUP_MAGIC) {
    throw new ProviderError('The downloaded file is not a Chawli Smart Farms backup');
  }
  if (expectedSha256 && createHash('sha256').update(file).digest('hex') !== expectedSha256) {
    throw new ProviderError('The downloaded backup does not match its recorded checksum — it may be damaged');
  }
}

export interface OAuthSpec {
  authorizeUrl: string;
  tokenUrl: string;
  scopes: string[];
  /** Extra query parameters for the sign-in page (offline access, consent prompt). */
  authorizeParams?: Record<string, string>;
}

/** OAuth 2.0 authorization-code flow with PKCE, token refresh and the "needs reconnect" signal. */
export abstract class OAuthBackupProvider extends BaseBackupProvider {
  protected abstract readonly spec: OAuthSpec;
  protected abstract revokeGrant(ctx: ProviderContext): Promise<void>;
  readonly oauth: OAuthSupport = {
    buildAuthorizeUrl: (input) => this.buildAuthorizeUrl(input),
    exchangeCode: (ctx, code, verifier, redirectUri) => this.exchangeCode(ctx, code, verifier, redirectUri),
    revoke: (ctx) => this.revokeGrant(ctx).catch(() => undefined),
  };

  /** Overridden when the token endpoint depends on settings (Microsoft tenant). */
  protected tokenUrl(_ctx: ProviderContext): string {
    return this.spec.tokenUrl;
  }

  protected authorizeUrlFor(_input: OAuthStartInput): string {
    return this.spec.authorizeUrl;
  }

  private buildAuthorizeUrl(input: OAuthStartInput): string {
    const url = new URL(this.authorizeUrlFor(input));
    const params: Record<string, string> = {
      response_type: 'code',
      client_id: input.clientId,
      redirect_uri: input.redirectUri,
      state: input.state,
      code_challenge: input.codeChallenge,
      code_challenge_method: 'S256',
      scope: this.spec.scopes.join(' '),
      ...this.spec.authorizeParams,
    };
    for (const [key, value] of Object.entries(params)) url.searchParams.set(key, value);
    return url.toString();
  }

  private async exchangeCode(ctx: ProviderContext, code: string, codeVerifier: string, redirectUri: string): Promise<OAuthTokens> {
    const client = this.requireClient(ctx);
    const tokens = await this.tokenCall(ctx, {
      grant_type: 'authorization_code',
      code,
      redirect_uri: redirectUri,
      code_verifier: codeVerifier,
      client_id: client.clientId,
      ...(client.clientSecret ? { client_secret: client.clientSecret } : {}),
    });
    if (!tokens.refreshToken) {
      throw new ProviderAuthError('The service did not allow lasting access. Connect again and accept every permission.');
    }
    return tokens;
  }

  /** A valid access token, refreshing (and saving) it when it is about to expire. */
  protected async accessToken(ctx: ProviderContext): Promise<string> {
    const { accessToken, refreshToken, expiresAt } = ctx.config;
    if (!refreshToken && !accessToken) throw new ProviderAuthError('Not signed in yet. Connect this destination first.');
    const expiry = expiresAt ? Date.parse(expiresAt) : 0;
    if (accessToken && expiry - ctx.now().getTime() > 60_000) return accessToken;
    if (!refreshToken) throw new ProviderAuthError('The sign-in expired. Connect this destination again.');

    const client = this.requireClient(ctx);
    const tokens = await this.tokenCall(ctx, {
      grant_type: 'refresh_token',
      refresh_token: refreshToken,
      client_id: client.clientId,
      ...(client.clientSecret ? { client_secret: client.clientSecret } : {}),
    });
    const patch: Record<string, string> = { accessToken: tokens.accessToken, expiresAt: tokens.expiresAt.toISOString() };
    if (tokens.refreshToken) patch.refreshToken = tokens.refreshToken;
    await ctx.persist(patch);
    Object.assign(ctx.config, patch);
    return tokens.accessToken;
  }

  protected requireClient(ctx: ProviderContext) {
    if (!ctx.oauthClient) throw new ProviderConfigError('This sign-in is not set up on the server yet. Ask the server administrator.');
    return ctx.oauthClient;
  }

  private async tokenCall(ctx: ProviderContext, params: Record<string, string>): Promise<OAuthTokens> {
    const response = await request(ctx.fetch, `${this.describe().label} sign-in`, this.tokenUrl(ctx), {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded', Accept: 'application/json' },
      body: new URLSearchParams(params).toString(),
      okStatuses: [400, 401],
    });
    let data: { access_token?: string; refresh_token?: string; expires_in?: number; error?: string; error_description?: string };
    try {
      data = (await response.json()) as typeof data;
    } catch {
      throw new ProviderUnavailableError(`${this.describe().label} sign-in: the answer was not understood`);
    }
    if (!response.ok || !data.access_token) {
      if (data.error === 'invalid_grant' || response.status === 401) {
        throw new ProviderAuthError('The sign-in expired or was removed. Connect this destination again.');
      }
      throw new ProviderAuthError(`${this.describe().label} sign-in failed${data.error ? ` (${data.error})` : ''}`);
    }
    return {
      accessToken: data.access_token,
      refreshToken: data.refresh_token,
      expiresAt: new Date(ctx.now().getTime() + (data.expires_in ?? 3600) * 1000),
    };
  }
}

/** Bearer header + JSON helpers shared by the three OAuth cloud providers. */
export function bearer(token: string): Record<string, string> {
  return { Authorization: `Bearer ${token}` };
}
