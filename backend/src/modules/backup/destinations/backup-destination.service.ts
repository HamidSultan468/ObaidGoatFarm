import { createHash, randomBytes } from 'node:crypto';
import {
  BadGatewayException,
  BadRequestException,
  ConflictException,
  Inject,
  Injectable,
  Logger,
  NotFoundException,
  ServiceUnavailableException,
} from '@nestjs/common';
import type { BackupDestination } from '@prisma/client';
import { EncryptionService } from '../../../common/crypto/encryption.service.js';
import { PrismaService } from '../../../prisma/prisma.service.js';
import type { DestinationsConfig } from './destinations.config.js';
import { NetworkPolicy } from './network-policy.js';
import { ProviderError } from './provider-errors.js';
import { BackupProviderRegistry } from './provider-registry.js';
import { backupFileName, type ConnectionTestResult, type ProviderContext, type ProviderDescriptor, type StoredBackup } from './provider.types.js';

export const BACKUP_DESTINATIONS_CONFIG = Symbol('BACKUP_DESTINATIONS_CONFIG');
export const BACKUP_HTTP_FETCH = Symbol('BACKUP_HTTP_FETCH');
export const BACKUP_NETWORK_POLICY = Symbol('BACKUP_NETWORK_POLICY');

/** Settings the app never sees: tokens and state the server keeps for itself. */
const INTERNAL_KEYS = new Set(['accessToken', 'refreshToken', 'expiresAt', 'folderId', 'hostKeyFingerprint']);
const OAUTH_STATE_MINUTES = 10;

export type DestinationStatus = 'PENDING_AUTH' | 'NOT_TESTED' | 'CONNECTED' | 'ERROR';

export interface DestinationView {
  id: string;
  providerId: string;
  label: string | null;
  isActive: boolean;
  status: string;
  accountLabel: string | null;
  lastTestedAt: Date | null;
  lastTestOk: boolean | null;
  lastError: string | null;
  createdAt: Date;
  /** Non-secret values the owner typed. */
  config: Record<string, string>;
  /** Names of secret fields that already have a value (the values themselves are never returned). */
  secretsSet: string[];
}

export interface UploadOutcome {
  destinationId: string;
  label: string;
  ok: boolean;
  error?: string;
}

interface OAuthState {
  w: string;
  u: string;
  d: string;
  p: string;
  v: string;
  e: number;
}

/** A workspace's extra backup targets: settings (encrypted), OAuth sign-in, connection tests and the upload / list / download / delete calls. */
@Injectable()
export class BackupDestinationService {
  private readonly logger = new Logger(BackupDestinationService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly encryption: EncryptionService,
    private readonly registry: BackupProviderRegistry,
    @Inject(BACKUP_DESTINATIONS_CONFIG) private readonly config: DestinationsConfig,
    @Inject(BACKUP_HTTP_FETCH) private readonly fetchFn: typeof fetch,
    @Inject(BACKUP_NETWORK_POLICY) private readonly network: NetworkPolicy,
  ) {}

  // --- Catalogue --------------------------------------------------------------------

  /** Every supported destination type, with whether the administrator has made it usable. */
  providers(): ProviderDescriptor[] {
    return this.registry.all().map((provider) => {
      const descriptor = provider.describe();
      if (!provider.oauth) return descriptor;
      if (!this.config.oauthClients[provider.id]) {
        return { ...descriptor, available: false, unavailableReason: 'The server administrator has not set up this sign-in yet.' };
      }
      if (!this.config.oauthRedirectBase) {
        return { ...descriptor, available: false, unavailableReason: 'The server administrator has not set the public web address (BACKUP_OAUTH_REDIRECT_BASE).' };
      }
      return descriptor;
    });
  }

  async list(workspaceId: string): Promise<DestinationView[]> {
    const rows = await this.prisma.backupDestination.findMany({ where: { workspaceId }, orderBy: { createdAt: 'asc' } });
    return rows.map((row) => this.view(row));
  }

  // --- Configure ------------------------------------------------------------------------

  async save(
    workspaceId: string,
    userId: string,
    providerId: string,
    dto: { label?: string; config?: Record<string, unknown>; isActive?: boolean },
  ): Promise<DestinationView> {
    return this.guard(async () => {
      const provider = this.registry.get(providerId);
      const descriptor = this.providers().find((d) => d.id === providerId)!;
      if (!descriptor.available) throw new BadRequestException(descriptor.unavailableReason ?? 'This destination is not available on this server');

      const existing = await this.prisma.backupDestination.findUnique({ where: { workspaceId_providerId: { workspaceId, providerId } } });
      const stored = existing ? this.open(existing) : {};
      const typed = sanitizeInput(dto.config ?? {});
      // A blank secret on edit means "keep the saved one".
      for (const field of descriptor.fields) {
        if (field.secret && !typed[field.key] && stored[field.key]) typed[field.key] = stored[field.key]!;
      }
      const check = provider.validateConfig(typed);
      if (!check.valid) throw new BadRequestException({ message: 'Some settings need attention', errors: check.errors });

      // Keep server-side state (tokens), replace what the owner controls.
      const values: Record<string, string> = { ...stored };
      for (const field of descriptor.fields) delete values[field.key];
      Object.assign(values, check.normalized);

      const isOAuth = !!provider.oauth;
      const critical = descriptor.fields.some((f) => f.key !== 'label' && stored[f.key] !== values[f.key]);
      const status: DestinationStatus = isOAuth ? (existing?.status === 'CONNECTED' ? 'CONNECTED' : 'PENDING_AUTH') : critical || !existing ? 'NOT_TESTED' : (existing.status as DestinationStatus);
      const label = dto.label?.trim().slice(0, 80) || null;
      const row = await this.prisma.backupDestination.upsert({
        where: { workspaceId_providerId: { workspaceId, providerId } },
        create: { workspaceId, providerId, label, configEncrypted: this.seal(values), isActive: dto.isActive ?? true, status, createdByUserId: userId },
        update: {
          label,
          configEncrypted: this.seal(values),
          ...(dto.isActive !== undefined ? { isActive: dto.isActive } : {}),
          status,
          ...(status === 'NOT_TESTED' ? { lastTestOk: null, lastError: null } : {}),
        },
      });
      return this.view(row);
    });
  }

  async setActive(workspaceId: string, destinationId: string, isActive: boolean): Promise<DestinationView> {
    const row = await this.require(workspaceId, destinationId);
    return this.view(await this.prisma.backupDestination.update({ where: { id: row.id }, data: { isActive } }));
  }

  /** Forgets the destination. Files already uploaded stay where they are — they belong to the owner's account. */
  async disconnect(workspaceId: string, destinationId: string): Promise<{ disconnected: true }> {
    const row = await this.require(workspaceId, destinationId);
    const provider = this.registry.get(row.providerId);
    if (provider.oauth) await provider.oauth.revoke(this.context(row)).catch(() => undefined);
    await this.prisma.backupDestination.delete({ where: { id: row.id } });
    return { disconnected: true };
  }

  // --- Test ---------------------------------------------------------------------------------

  async test(workspaceId: string, destinationId: string): Promise<{ result: ConnectionTestResult; destination: DestinationView }> {
    const row = await this.require(workspaceId, destinationId);
    const provider = this.registry.get(row.providerId);
    let result: ConnectionTestResult;
    try {
      result = await provider.testConnection(this.context(row));
    } catch (error) {
      this.logger.warn(`Connection test for ${row.providerId} failed unexpectedly: ${(error as Error).message}`);
      result = { ok: false, message: 'The connection test could not be completed' };
    }
    const updated = await this.prisma.backupDestination.update({
      where: { id: row.id },
      data: {
        lastTestedAt: new Date(),
        lastTestOk: result.ok,
        lastError: result.ok ? null : result.message.slice(0, 300),
        status: result.ok ? 'CONNECTED' : 'ERROR',
        ...(result.accountLabel ? { accountLabel: result.accountLabel.slice(0, 120) } : {}),
      },
    });
    return { result, destination: this.view(updated) };
  }

  // --- OAuth ---------------------------------------------------------------------------------

  async startOAuth(workspaceId: string, userId: string, providerId: string): Promise<{ authUrl: string; destination: DestinationView }> {
    return this.guard(async () => {
      const provider = this.registry.get(providerId);
      const oauth = provider.oauth;
      const client = this.config.oauthClients[providerId];
      if (!oauth) throw new BadRequestException('This destination does not use a browser sign-in');
      if (!client || !this.config.oauthRedirectBase) {
        throw new BadRequestException('This sign-in is not set up on the server yet. Ask the server administrator.');
      }
      const row = await this.prisma.backupDestination.upsert({
        where: { workspaceId_providerId: { workspaceId, providerId } },
        create: { workspaceId, providerId, configEncrypted: this.seal({}), status: 'PENDING_AUTH', createdByUserId: userId },
        update: {},
      });
      const verifier = randomBytes(32).toString('base64url');
      const state: OAuthState = { w: workspaceId, u: userId, d: row.id, p: providerId, v: verifier, e: Date.now() + OAUTH_STATE_MINUTES * 60_000 };
      const authUrl = oauth.buildAuthorizeUrl({
        clientId: client.clientId,
        redirectUri: this.redirectUri(),
        // Encrypted and authenticated: a forged or edited state fails to decrypt.
        state: this.encryption.encrypt(JSON.stringify(state)),
        codeChallenge: createHash('sha256').update(verifier).digest('base64url'),
        tenant: client.tenant,
      });
      return { authUrl, destination: this.view(row) };
    });
  }

  /** The provider's redirect lands here (no login: the browser has no app token). Everything is checked through the encrypted state. */
  async completeOAuth(code: string | undefined, stateToken: string | undefined, providerError?: string): Promise<{ ok: boolean; message: string; provider?: string }> {
    let state: OAuthState;
    try {
      state = JSON.parse(this.encryption.decrypt(stateToken ?? '')) as OAuthState;
    } catch {
      return { ok: false, message: 'This sign-in link is not valid. Go back to the app and try again.' };
    }
    if (state.e < Date.now()) return { ok: false, message: 'This sign-in link expired. Go back to the app and try again.' };
    const row = await this.prisma.backupDestination.findFirst({ where: { id: state.d, workspaceId: state.w, providerId: state.p } });
    if (!row) return { ok: false, message: 'This destination no longer exists. Go back to the app and try again.' };
    const label = this.registry.get(row.providerId).describe().label;
    if (providerError || !code) {
      await this.prisma.backupDestination.update({ where: { id: row.id }, data: { status: 'PENDING_AUTH', lastError: 'The sign-in was cancelled or refused' } });
      return { ok: false, message: 'The sign-in was cancelled or refused.', provider: label };
    }
    try {
      const provider = this.registry.get(row.providerId);
      const ctx = this.context(row);
      const tokens = await provider.oauth!.exchangeCode(ctx, code, state.v, this.redirectUri());
      await ctx.persist({
        accessToken: tokens.accessToken,
        ...(tokens.refreshToken ? { refreshToken: tokens.refreshToken } : {}),
        expiresAt: tokens.expiresAt.toISOString(),
      });
      const tested = await this.test(row.workspaceId, row.id);
      return { ok: tested.result.ok, message: tested.result.ok ? 'Connected. You can close this page and return to the app.' : tested.result.message, provider: label };
    } catch (error) {
      const message = error instanceof ProviderError ? error.message : 'The sign-in could not be completed';
      await this.prisma.backupDestination.update({ where: { id: row.id }, data: { status: 'ERROR', lastError: message.slice(0, 300) } });
      return { ok: false, message, provider: label };
    }
  }

  // --- Use ------------------------------------------------------------------------------------

  async listRemote(workspaceId: string, destinationId: string): Promise<Array<{ ref: string; name: string; sizeBytes: number; modifiedAt: Date | null }>> {
    return this.guard(async () => {
      const row = await this.require(workspaceId, destinationId);
      return this.registry.get(row.providerId).listBackups(this.context(row));
    });
  }

  /** The verified encrypted file for a remote backup, ready for the normal restore path. */
  async fetchFile(workspaceId: string, destinationId: string, ref: string): Promise<Buffer> {
    return this.guard(async () => {
      if (!ref?.trim()) throw new BadRequestException('Choose a backup file');
      const row = await this.require(workspaceId, destinationId);
      const known = await this.prisma.backupRemoteCopy.findFirst({ where: { destinationId: row.id, remoteRef: ref, status: 'UPLOADED' } });
      return this.registry.get(row.providerId).restoreBackup(this.context(row), ref, known?.sha256);
    });
  }

  /** Sends one finished backup to every active destination. A failure is recorded and reported; it never fails the backup itself. */
  async uploadToAll(workspaceId: string, backup: { id: string; startedAt: Date }, file: Buffer): Promise<UploadOutcome[]> {
    const rows = await this.prisma.backupDestination.findMany({
      where: { workspaceId, isActive: true, status: { not: 'PENDING_AUTH' } },
      orderBy: { createdAt: 'asc' },
    });
    const outcomes: UploadOutcome[] = [];
    for (const row of rows) outcomes.push(await this.uploadOne(row, backup, file));
    return outcomes;
  }

  async uploadToOne(workspaceId: string, destinationId: string, backup: { id: string; startedAt: Date }, file: Buffer): Promise<UploadOutcome> {
    const row = await this.require(workspaceId, destinationId);
    if (row.status === 'PENDING_AUTH') throw new ConflictException('Connect this destination first');
    return this.uploadOne(row, backup, file);
  }

  /** Where each backup has been copied, for the backup list. */
  async copiesFor(backupIds: string[]): Promise<Map<string, Array<{ destinationId: string; providerId: string; status: string; error: string | null }>>> {
    const copies = await this.prisma.backupRemoteCopy.findMany({
      where: { backupId: { in: backupIds } },
      include: { destination: { select: { providerId: true } } },
      orderBy: { createdAt: 'asc' },
    });
    const byBackup = new Map<string, Array<{ destinationId: string; providerId: string; status: string; error: string | null }>>();
    for (const copy of copies) {
      const list = byBackup.get(copy.backupId) ?? [];
      list.push({ destinationId: copy.destinationId, providerId: copy.destination.providerId, status: copy.status, error: copy.error });
      byBackup.set(copy.backupId, list);
    }
    return byBackup;
  }

  /** Removes the remote copies of a backup that is being deleted. Best effort: an unreachable cloud must not block deleting locally. */
  async deleteRemoteCopies(backupId: string): Promise<void> {
    const copies = await this.prisma.backupRemoteCopy.findMany({ where: { backupId, status: 'UPLOADED', remoteRef: { not: null } }, include: { destination: true } });
    for (const copy of copies) {
      try {
        await this.registry.get(copy.destination.providerId).deleteBackup(this.context(copy.destination), copy.remoteRef!);
      } catch (error) {
        this.logger.warn(`Could not delete remote copy ${copy.id} on ${copy.destination.providerId}: ${(error as Error).message}`);
      }
    }
  }

  // --- internals ----------------------------------------------------------------------------------

  private async uploadOne(row: BackupDestination, backup: { id: string; startedAt: Date }, file: Buffer): Promise<UploadOutcome> {
    const label = row.label ?? this.registry.get(row.providerId).describe().label;
    const sha256 = createHash('sha256').update(file).digest('hex');
    try {
      const stored: StoredBackup = await this.registry.get(row.providerId).uploadBackup(this.context(row), backupFileName(row.workspaceId, backup.id, backup.startedAt), file);
      if (stored.sizeBytes > 0 && stored.sizeBytes !== file.length) {
        throw new ProviderError(`The copy is ${stored.sizeBytes} bytes but the backup is ${file.length} bytes`);
      }
      await this.prisma.backupRemoteCopy.create({
        data: { backupId: backup.id, destinationId: row.id, remoteRef: stored.ref, status: 'UPLOADED', sizeBytes: file.length, sha256 },
      });
      await this.prisma.backupDestination.update({ where: { id: row.id }, data: { status: 'CONNECTED', lastError: null } });
      return { destinationId: row.id, label, ok: true };
    } catch (error) {
      const message = (error instanceof ProviderError ? error.message : 'Unexpected problem while uploading').slice(0, 300);
      this.logger.warn(`Upload of backup ${backup.id} to ${row.providerId} failed: ${message}`);
      await this.prisma.backupRemoteCopy.create({ data: { backupId: backup.id, destinationId: row.id, status: 'FAILED', error: message, sizeBytes: file.length, sha256 } });
      await this.prisma.backupDestination.update({ where: { id: row.id }, data: { lastError: message, ...(error instanceof ProviderError && error.kind === 'auth' ? { status: 'ERROR' } : {}) } });
      return { destinationId: row.id, label, ok: false, error: message };
    }
  }

  private context(row: BackupDestination): ProviderContext {
    const values = this.open(row);
    return {
      config: values,
      fetch: this.fetchFn,
      network: this.network,
      oauthClient: this.config.oauthClients[row.providerId] ?? null,
      now: () => new Date(),
      persist: async (patch) => {
        Object.assign(values, patch);
        await this.prisma.backupDestination.update({ where: { id: row.id }, data: { configEncrypted: this.seal(values) } });
      },
    };
  }

  private redirectUri(): string {
    return `${this.config.oauthRedirectBase}/backup-oauth/callback`;
  }

  private seal(values: Record<string, string>): string {
    return this.encryption.encrypt(JSON.stringify(values));
  }

  private open(row: Pick<BackupDestination, 'configEncrypted'>): Record<string, string> {
    return JSON.parse(this.encryption.decrypt(row.configEncrypted)) as Record<string, string>;
  }

  private async require(workspaceId: string, destinationId: string): Promise<BackupDestination> {
    const row = await this.prisma.backupDestination.findFirst({ where: { id: destinationId, workspaceId } });
    if (!row) throw new NotFoundException('Backup destination not found');
    return row;
  }

  private view(row: BackupDestination): DestinationView {
    const descriptor = this.registry.get(row.providerId).describe();
    const values = this.open(row);
    const config: Record<string, string> = {};
    const secretsSet: string[] = [];
    for (const field of descriptor.fields) {
      const value = values[field.key];
      if (value === undefined || value === '' || INTERNAL_KEYS.has(field.key)) continue;
      if (field.secret) secretsSet.push(field.key);
      else config[field.key] = value;
    }
    return {
      id: row.id,
      providerId: row.providerId,
      label: row.label,
      isActive: row.isActive,
      status: row.status,
      accountLabel: row.accountLabel,
      lastTestedAt: row.lastTestedAt,
      lastTestOk: row.lastTestOk,
      lastError: row.lastError,
      createdAt: row.createdAt,
      config,
      secretsSet,
    };
  }

  /** Turns a provider failure into a clean 4xx/5xx the app can show — never a raw 500. */
  private async guard<T>(work: () => Promise<T>): Promise<T> {
    try {
      return await work();
    } catch (error) {
      if (!(error instanceof ProviderError)) {
        if (error instanceof Error && 'getStatus' in error) throw error; // already an HTTP exception
        this.logger.error(`Backup destination call failed: ${(error as Error).message}`);
        throw new ServiceUnavailableException('The backup destination could not be reached');
      }
      switch (error.kind) {
        case 'config':
        case 'rejected':
          throw new BadRequestException(error.message);
        case 'auth':
          throw new ConflictException(error.message);
        case 'not_found':
          throw new NotFoundException(error.message);
        default:
          throw new BadGatewayException(error.message);
      }
    }
  }
}

/** Only plain strings from the request; numbers and booleans become text; objects and arrays are dropped. Bounded in size. */
export function sanitizeInput(input: Record<string, unknown>): Record<string, string> {
  const out: Record<string, string> = {};
  for (const [key, value] of Object.entries(input).slice(0, 40)) {
    if (!/^[A-Za-z][A-Za-z0-9]{0,40}$/.test(key) || INTERNAL_KEYS.has(key)) continue;
    if (typeof value === 'string') out[key] = value.slice(0, 2000);
    else if (typeof value === 'number' || typeof value === 'boolean') out[key] = String(value);
  }
  return out;
}
