import { BadRequestException, ConflictException, Injectable, Logger, NotFoundException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Prisma, type AttachmentModule, type WhatsAppConfig, type WorkspaceRole } from '@prisma/client';
import { randomBytes } from 'node:crypto';
import { EncryptionService } from '../../common/crypto/encryption.service.js';
import { RECORD_WRITERS } from '../../common/roles/record-roles.js';
import { PlatformSettingsService } from '../platform/platform-settings.service.js';
import { PrismaService } from '../../prisma/prisma.service.js';
import { AiService } from '../ai/ai.service.js';
import { DocumentsService } from '../documents/documents.service.js';
import { graphCheck, overallStatus, repliesCheck, webhookCheck, type HealthCheck } from './whatsapp.health.js';
import { detectLanguage, parseIntent, type QueryTopic, type ReplyLanguage, type WhatsAppIntent } from './whatsapp.intents.js';
import { VoiceNotConfiguredError, WhatsAppMediaService } from './whatsapp.media.js';
import { WhatsAppQueryService } from './whatsapp.queries.js';
import { reply as t } from './whatsapp.replies.js';
import { hashLinkCode, isValidSignature, newLinkCode, normalizePhone } from './whatsapp.util.js';

const LINK_CODE_TTL_MS = 15 * 60_000;
const MAX_LINK_ATTEMPTS = 5;
const GRAPH_TIMEOUT_MS = 15_000;

/** The parts of Meta's webhook payload this module reads. */
interface WebhookPayload {
  object?: string;
  entry?: Array<{
    changes?: Array<{
      value?: {
        metadata?: { phone_number_id?: string };
        messages?: InboundMessage[];
      };
    }>;
  }>;
}

interface InboundMessage {
  id: string;
  from: string;
  type: string;
  text?: { body?: string };
  image?: { id: string; caption?: string; mime_type?: string };
  document?: { id: string; caption?: string; filename?: string; mime_type?: string };
  audio?: { id: string; mime_type?: string; voice?: boolean };
}

/** The result of running one command, shown in the app's "Try a command" panel and sent back on WhatsApp. */
export interface CommandResult {
  intent: WhatsAppIntent['type'];
  topic?: QueryTopic;
  language: ReplyLanguage;
  reply: string;
  draftId?: string;
  status: 'ANSWERED' | 'DRAFT_CREATED' | 'BLOCKED' | 'FAILED' | 'HELP';
}

const RECEIPT_WORDS = /\b(receipt|raseed|rasid|bill|invoice)\b|رسید/i;

@Injectable()
export class WhatsAppService {
  private readonly logger = new Logger(WhatsAppService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly encryption: EncryptionService,
    private readonly ai: AiService,
    private readonly documents: DocumentsService,
    private readonly media: WhatsAppMediaService,
    private readonly queries: WhatsAppQueryService,
    private readonly platformSettings: PlatformSettingsService,
  ) {}

  // --- Configuration (OWNER/ADMIN) ------------------------------------------

  async getConfig(workspaceId: string) {
    const [config, workspace] = await Promise.all([
      this.prisma.whatsAppConfig.findUnique({ where: { workspaceId } }),
      this.prisma.workspace.findUnique({ where: { id: workspaceId }, select: { whatsappBusinessNumber: true } }),
    ]);
    // The number the owner typed, kept even before the Meta credentials are added.
    const businessNumber = workspace?.whatsappBusinessNumber ?? config?.displayPhone ?? null;
    if (!config) return { configured: false, businessNumber };
    return {
      configured: true,
      businessNumber,
      phoneNumberId: config.phoneNumberId,
      displayPhone: config.displayPhone,
      verifyToken: config.verifyToken,
      isEnabled: config.isEnabled,
      webhookPath: '/whatsapp/webhook',
    };
  }

  /** Saves the WhatsApp Business number (as E.164). Connecting still needs the Meta credentials (saveConfig). */
  async saveBusinessNumber(workspaceId: string, rawNumber: string) {
    const number = normalizePhone(rawNumber);
    if (!number) throw new BadRequestException('Enter a valid WhatsApp Business number, e.g. +92 300 1234567');
    await this.prisma.workspace.update({ where: { id: workspaceId }, data: { whatsappBusinessNumber: number } });
    await this.prisma.whatsAppConfig.updateMany({ where: { workspaceId }, data: { displayPhone: number } });
    return this.getConfig(workspaceId);
  }

  async clearBusinessNumber(workspaceId: string) {
    await this.prisma.workspace.update({ where: { id: workspaceId }, data: { whatsappBusinessNumber: null } });
    await this.prisma.whatsAppConfig.updateMany({ where: { workspaceId }, data: { displayPhone: null } });
    return this.getConfig(workspaceId);
  }

  async saveConfig(workspaceId: string, dto: { phoneNumberId: string; displayPhone?: string; accessToken: string; appSecret: string; isEnabled?: boolean }) {
    const saved = await this.prisma.workspace.findUnique({ where: { id: workspaceId }, select: { whatsappBusinessNumber: true } });
    const data = {
      phoneNumberId: dto.phoneNumberId,
      displayPhone: dto.displayPhone ?? saved?.whatsappBusinessNumber ?? undefined,
      accessTokenEncrypted: this.encryption.encrypt(dto.accessToken),
      appSecretEncrypted: this.encryption.encrypt(dto.appSecret),
      isEnabled: dto.isEnabled ?? true,
    };
    try {
      await this.prisma.whatsAppConfig.upsert({
        where: { workspaceId },
        create: { workspaceId, verifyToken: randomBytes(24).toString('hex'), ...data },
        update: data,
      });
    } catch (error) {
      if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2002') {
        throw new ConflictException('This WhatsApp number is already connected to another workspace');
      }
      throw error;
    }
    return this.getConfig(workspaceId);
  }

  async removeConfig(workspaceId: string) {
    await this.prisma.whatsAppConfig.deleteMany({ where: { workspaceId } });
    return { deleted: true };
  }

  // --- Linking a member's phone ------------------------------------------------

  /** Starts (or restarts) linking for the signed-in user; returns the one-time code to send from WhatsApp. */
  async startLink(workspaceId: string, userId: string, rawPhone: string) {
    const config = await this.prisma.whatsAppConfig.findUnique({ where: { workspaceId } });
    if (!config || !config.isEnabled) throw new BadRequestException('WhatsApp is not connected for this workspace yet');
    const phoneE164 = normalizePhone(rawPhone);
    if (!phoneE164) throw new BadRequestException('Enter a valid phone number, e.g. +92 300 1234567');

    const taken = await this.prisma.whatsAppLink.findUnique({ where: { workspaceId_phoneE164: { workspaceId, phoneE164 } } });
    if (taken && taken.userId !== userId) throw new ConflictException('This phone number is linked to another member');

    const { code, hash } = newLinkCode();
    await this.prisma.whatsAppLink.upsert({
      where: { workspaceId_userId: { workspaceId, userId } },
      create: { workspaceId, userId, phoneE164, linkCodeHash: hash, linkCodeExpiresAt: new Date(Date.now() + LINK_CODE_TTL_MS) },
      update: { phoneE164, verifiedAt: null, linkCodeHash: hash, linkCodeExpiresAt: new Date(Date.now() + LINK_CODE_TTL_MS), failedAttempts: 0 },
    });
    return {
      phoneE164,
      code,
      expiresInMinutes: LINK_CODE_TTL_MS / 60_000,
      instructions: `From ${phoneE164}, send "LINK ${code}" on WhatsApp to ${config.displayPhone ?? 'the business number'} within 15 minutes.`,
    };
  }

  async myLink(workspaceId: string, userId: string) {
    const link = await this.prisma.whatsAppLink.findUnique({ where: { workspaceId_userId: { workspaceId, userId } } });
    return link ? { phoneE164: link.phoneE164, verified: link.verifiedAt !== null, verifiedAt: link.verifiedAt } : null;
  }

  async unlink(workspaceId: string, userId: string) {
    await this.prisma.whatsAppLink.deleteMany({ where: { workspaceId, userId } });
    return { deleted: true };
  }

  listLinks(workspaceId: string) {
    return this.prisma.whatsAppLink.findMany({
      where: { workspaceId },
      select: { id: true, phoneE164: true, verifiedAt: true, createdAt: true, user: { select: { id: true, fullName: true, email: true } } },
      orderBy: { createdAt: 'desc' },
    });
  }

  async removeLink(workspaceId: string, linkId: string) {
    const result = await this.prisma.whatsAppLink.deleteMany({ where: { id: linkId, workspaceId } });
    if (result.count === 0) throw new NotFoundException('Link not found');
    return { deleted: true };
  }

  listMessages(workspaceId: string) {
    return this.prisma.whatsAppMessageLog.findMany({ where: { workspaceId }, orderBy: { createdAt: 'desc' }, take: 200 });
  }

  // --- Webhook ---------------------------------------------------------------------

  /** GET verification handshake: echo the challenge only for a token we issued. */
  async verifyWebhook(mode?: string, token?: string, challenge?: string): Promise<string | null> {
    if (mode !== 'subscribe' || !token || !challenge) return null;
    const config = await this.prisma.whatsAppConfig.findUnique({ where: { verifyToken: token } });
    return config ? challenge : null;
  }

  /**
   * Validates the signature for the workspace the payload is addressed to.
   * Returns the work to do (run after replying 200 to Meta), or null when the
   * request must be rejected.
   */
  async acceptWebhook(rawBody: Buffer | undefined, signature: string | undefined): Promise<(() => Promise<void>) | null> {
    if (!rawBody) return null;
    let payload: WebhookPayload;
    try {
      payload = JSON.parse(rawBody.toString('utf8')) as WebhookPayload;
    } catch {
      return null;
    }
    const phoneNumberIds = new Set(
      (payload.entry ?? []).flatMap((e) => (e.changes ?? []).map((c) => c.value?.metadata?.phone_number_id)).filter((id): id is string => !!id),
    );
    if (phoneNumberIds.size !== 1) return null;
    const config = await this.prisma.whatsAppConfig.findUnique({ where: { phoneNumberId: [...phoneNumberIds][0] } });
    if (!config || !isValidSignature(this.encryption.decrypt(config.appSecretEncrypted), rawBody, signature)) return null;
    if (!config.isEnabled) return async () => undefined;

    const messages = (payload.entry ?? []).flatMap((e) => (e.changes ?? []).flatMap((c) => c.value?.messages ?? []));
    return async () => {
      for (const message of messages) {
        try {
          await this.handleMessage(config, message);
        } catch (error) {
          this.logger.error(`WhatsApp message ${message.id} failed: ${(error as Error).message}`);
        }
      }
    };
  }

  private async handleMessage(config: WhatsAppConfig, message: InboundMessage) {
    const phoneE164 = normalizePhone(message.from) ?? `+${message.from}`;
    const loggedBody = message.text?.body ?? message.image?.caption ?? message.document?.caption ?? (message.audio ? '[voice note]' : `[${message.type}]`);
    // Unique waMessageId: Meta retries are recorded (and processed) once.
    try {
      await this.prisma.whatsAppMessageLog.create({
        data: { workspaceId: config.workspaceId, direction: 'INBOUND', waMessageId: message.id, phoneE164, body: loggedBody.slice(0, 2000), status: 'RECEIVED' },
      });
    } catch (error) {
      if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2002') return;
      throw error;
    }
    const finish = (status: 'PROCESSED' | 'IGNORED' | 'FAILED', extra: { error?: string; draftId?: string; body?: string } = {}) =>
      this.prisma.whatsAppMessageLog.update({ where: { waMessageId: message.id }, data: { status, ...extra } });

    const link = await this.prisma.whatsAppLink.findUnique({ where: { workspaceId_phoneE164: { workspaceId: config.workspaceId, phoneE164 } } });

    // LINK <code> is the only thing an unlinked number may do.
    if (message.type === 'text' && message.text?.body) {
      const parsed = parseIntent(message.text.body);
      if (parsed.intent.type === 'link') {
        await this.completeLink(config, phoneE164, link, parsed.intent.code, parsed.language, finish);
        return;
      }
    }

    const lang = detectLanguage(loggedBody);
    if (!link?.verifiedAt) {
      await finish('IGNORED', { error: 'Phone number is not linked' });
      await this.reply(config, phoneE164, t(lang, 'notLinked'));
      return;
    }
    const role = await this.roleOf(config.workspaceId, link.userId);
    if (!role) {
      await finish('IGNORED', { error: 'Linked member is no longer active in this workspace' });
      await this.reply(config, phoneE164, t(lang, 'notLinked'));
      return;
    }

    switch (message.type) {
      case 'text': {
        const result = await this.runCommand(config.workspaceId, link.userId, role, message.text?.body ?? '', phoneE164);
        await finish(result.status === 'FAILED' ? 'FAILED' : result.status === 'BLOCKED' ? 'IGNORED' : 'PROCESSED', {
          draftId: result.draftId,
          ...(result.status === 'FAILED' || result.status === 'BLOCKED' ? { error: `${result.intent}: ${result.status}` } : {}),
        });
        await this.reply(config, phoneE164, result.reply);
        return;
      }
      case 'audio':
        await this.handleVoice(config, phoneE164, link.userId, role, message, finish);
        return;
      case 'image':
      case 'document':
        await this.handlePhoto(config, phoneE164, link.userId, role, message, finish);
        return;
      default:
        await finish('IGNORED', { error: `Unsupported message type: ${message.type}` });
        await this.reply(config, phoneE164, t(lang, 'unsupported'));
    }
  }

  private async completeLink(
    config: WhatsAppConfig,
    phoneE164: string,
    link: { id: string; verifiedAt: Date | null; linkCodeHash: string | null; linkCodeExpiresAt: Date | null; failedAttempts: number } | null,
    code: string,
    lang: ReplyLanguage,
    finish: (status: 'PROCESSED' | 'IGNORED' | 'FAILED', extra?: { error?: string }) => Promise<unknown>,
  ) {
    const ok =
      link &&
      !link.verifiedAt &&
      link.linkCodeHash === hashLinkCode(code) &&
      link.linkCodeExpiresAt !== null &&
      link.linkCodeExpiresAt > new Date() &&
      link.failedAttempts < MAX_LINK_ATTEMPTS;
    if (ok) {
      await this.prisma.whatsAppLink.update({ where: { id: link.id }, data: { verifiedAt: new Date(), linkCodeHash: null, linkCodeExpiresAt: null } });
      await finish('PROCESSED');
      await this.reply(config, phoneE164, `${t(lang, 'linked')}\n\n${t(lang, 'help')}`);
      return;
    }
    if (link && !link.verifiedAt) {
      const attempts = link.failedAttempts + 1;
      // Too many wrong codes: the code is burned and the user must request a new one in the app.
      await this.prisma.whatsAppLink.update({
        where: { id: link.id },
        data: { failedAttempts: attempts, ...(attempts >= MAX_LINK_ATTEMPTS ? { linkCodeHash: null, linkCodeExpiresAt: null } : {}) },
      });
    }
    await finish('IGNORED', { error: 'Invalid or expired link code' });
    await this.reply(config, phoneE164, t(lang, 'badCode'));
  }

  private async roleOf(workspaceId: string, userId: string): Promise<WorkspaceRole | null> {
    const membership = await this.prisma.workspaceMembership.findUnique({ where: { userId_workspaceId: { userId, workspaceId } } });
    return membership?.isActive ? membership.role : null;
  }

  /**
   * One command, from a WhatsApp message, a voice-note transcript, or the
   * app's "Try a command" box. Queries are read-only; anything that would
   * change records becomes a PENDING draft that a person must approve in the
   * app; deleting, reversing and sending money are refused outright.
   */
  async runCommand(workspaceId: string, userId: string, role: WorkspaceRole, text: string, sourcePhone?: string): Promise<CommandResult> {
    const { intent, language } = parseIntent(text);
    switch (intent.type) {
      case 'link':
        // Linking only makes sense from the phone being linked.
        return { intent: 'link', language, status: 'FAILED', reply: t(language, 'badCode') };
      case 'help':
        return { intent: 'help', language, status: 'HELP', reply: t(language, 'help') };
      case 'blocked':
        return { intent: 'blocked', language, status: 'BLOCKED', reply: t(language, intent.reason === 'DESTRUCTIVE' ? 'blockedDestructive' : 'blockedTransfer') };
      case 'query': {
        const answer = await this.queries.answer(workspaceId, userId, role, intent.topic, intent.period, language);
        return { intent: 'query', topic: intent.topic, language, status: 'ANSWERED', reply: answer };
      }
      case 'record': {
        if (!RECORD_WRITERS.includes(role)) return { intent: 'record', language, status: 'BLOCKED', reply: t(language, 'notWriter') };
        try {
          const draft = sourcePhone
            ? await this.ai.draftFromExternalText(workspaceId, intent.text, sourcePhone, userId)
            : await this.ai.draftFromText(workspaceId, userId, intent.text);
          return { intent: 'record', language, status: 'DRAFT_CREATED', draftId: draft.id, reply: t(language, 'draftCreated', { summary: draft.summary }) };
        } catch (error) {
          return { intent: 'record', language, status: 'FAILED', reply: t(language, 'draftFailed', { reason: (error as Error).message.split('(')[0].trim() }) };
        }
      }
    }
  }

  private async handleVoice(
    config: WhatsAppConfig,
    phoneE164: string,
    userId: string,
    role: WorkspaceRole,
    message: InboundMessage,
    finish: (status: 'PROCESSED' | 'IGNORED' | 'FAILED', extra?: { error?: string; draftId?: string; body?: string }) => Promise<unknown>,
  ) {
    if (!this.media.voiceEnabled || !message.audio) {
      await finish('IGNORED', { error: 'Voice notes are off (no speech-to-text configured)' });
      await this.reply(config, phoneE164, t('roman', 'voiceOff'));
      return;
    }
    let transcript: string;
    try {
      const audio = await this.media.downloadVoice(config, message.audio.id);
      transcript = await this.media.transcribe(audio.buffer, message.audio.mime_type ?? audio.mimeType);
    } catch (error) {
      const off = error instanceof VoiceNotConfiguredError;
      await finish(off ? 'IGNORED' : 'FAILED', { error: (error as Error).message.slice(0, 500) });
      await this.reply(config, phoneE164, t('roman', off ? 'voiceOff' : 'voiceFailed'));
      return;
    }
    const result = await this.runCommand(config.workspaceId, userId, role, transcript, phoneE164);
    await finish(result.status === 'FAILED' ? 'FAILED' : 'PROCESSED', { body: `[voice] ${transcript}`.slice(0, 2000), draftId: result.draftId });
    await this.reply(config, phoneE164, `${t(result.language, 'heard', { text: transcript.slice(0, 300) })}\n\n${result.reply}`);
  }

  /**
   * A photo (or PDF) from WhatsApp is filed into the folder its caption
   * names: an animal tag ("G-12") → that animal's documents; a land parcel's
   * name → that parcel's documents; anything else → General documents. A
   * caption saying "receipt"/"raseed" also produces an expense draft.
   */
  private async handlePhoto(
    config: WhatsAppConfig,
    phoneE164: string,
    userId: string,
    role: WorkspaceRole,
    message: InboundMessage,
    finish: (status: 'PROCESSED' | 'IGNORED' | 'FAILED', extra?: { error?: string; draftId?: string }) => Promise<unknown>,
  ) {
    const caption = (message.image?.caption ?? message.document?.caption ?? '').trim();
    const lang = detectLanguage(caption);
    const mediaId = message.image?.id ?? message.document?.id;
    if (!RECORD_WRITERS.includes(role) || !mediaId) {
      await finish('IGNORED', { error: 'Not allowed to add documents' });
      await this.reply(config, phoneE164, t(lang, mediaId ? 'notWriter' : 'unsupported'));
      return;
    }
    try {
      const file = await this.media.download(config, mediaId);
      const folder = await this.resolveFolder(config.workspaceId, caption);
      const extension = file.mimeType.includes('pdf') ? 'pdf' : file.mimeType.includes('png') ? 'png' : file.mimeType.includes('webp') ? 'webp' : 'jpg';
      const fileName = message.document?.filename ?? `whatsapp-${new Date().toISOString().slice(0, 10)}.${extension}`;
      const attachment = await this.documents.upload(
        config.workspaceId,
        userId,
        { module: folder.module, recordId: folder.recordId, title: caption.slice(0, 200) || `WhatsApp ${new Date().toISOString().slice(0, 10)}` },
        { originalname: fileName, size: file.buffer.length, buffer: file.buffer },
      );
      let text = t(lang, 'photoSaved', { folder: folder.label(lang) });
      let draftId: string | undefined;
      if (folder.isReceipt) {
        try {
          const draft = await this.ai.draftFromReceipt(config.workspaceId, userId, attachment.id, caption);
          draftId = draft.id;
          text += `\n${t(lang, 'receiptDraft', { summary: draft.summary })}`;
        } catch (error) {
          text += `\n${t(lang, 'draftFailed', { reason: (error as Error).message.split('(')[0].trim() })}`;
        }
      }
      await finish('PROCESSED', { draftId });
      await this.reply(config, phoneE164, text);
    } catch (error) {
      const reason = (error as Error).message;
      await finish('FAILED', { error: reason.slice(0, 500) });
      await this.reply(config, phoneE164, t(lang, 'photoFailed', { reason: reason.split('(')[0].trim() }));
    }
  }

  /** Caption → documents folder (existing attachment modules; no new storage or schema). */
  async resolveFolder(
    workspaceId: string,
    caption: string,
  ): Promise<{ module: AttachmentModule; recordId?: string; isReceipt: boolean; label: (lang: ReplyLanguage) => string }> {
    const lower = caption.toLowerCase();
    const isReceipt = RECEIPT_WORDS.test(caption);
    const tokens = caption
      .split(/[\s,;:]+/)
      .filter((token) => token.length >= 2)
      .slice(0, 12);
    if (tokens.length) {
      const animal = await this.prisma.animal.findFirst({
        where: { workspaceId, OR: tokens.map((token) => ({ tagNumber: { equals: token, mode: 'insensitive' as const } })) },
        select: { id: true, tagNumber: true },
      });
      if (animal) return { module: 'ANIMAL', recordId: animal.id, isReceipt, label: (lang) => t(lang, 'folderAnimal', { tag: animal.tagNumber }) };
    }
    if (lower) {
      const parcels = await this.prisma.landParcel.findMany({ where: { workspaceId }, select: { id: true, name: true } });
      const parcel = parcels.filter((p) => p.name.length >= 2 && lower.includes(p.name.toLowerCase())).sort((a, b) => b.name.length - a.name.length)[0];
      if (parcel) return { module: 'LAND', recordId: parcel.id, isReceipt, label: (lang) => t(lang, 'folderLand', { name: parcel.name }) };
    }
    return { module: 'GENERAL', isReceipt, label: (lang) => t(lang, isReceipt ? 'folderReceipts' : 'folderGeneral') };
  }

  // --- Health check ------------------------------------------------------------------

  /** Connection diagnostics for the app's WhatsApp screen (OWNER/ADMIN). */
  async health(workspaceId: string, userId: string) {
    const checks: HealthCheck[] = [];
    const config = await this.prisma.whatsAppConfig.findUnique({ where: { workspaceId } });
    if (!config) {
      checks.push({ key: 'CONFIG', level: 'FAIL', detail: 'WhatsApp Business details have not been entered' });
    } else {
      checks.push({ key: 'CONFIG', level: 'OK', detail: config.displayPhone ?? config.phoneNumberId });
      checks.push(config.isEnabled ? { key: 'ENABLED', level: 'OK' } : { key: 'ENABLED', level: 'FAIL', detail: 'Turned off in Settings' });
      checks.push(graphCheck(await this.probeGraph(config)));
      const [lastInbound, lastOutbound] = await Promise.all([
        this.prisma.whatsAppMessageLog.findFirst({ where: { workspaceId, direction: 'INBOUND' }, orderBy: { createdAt: 'desc' }, select: { createdAt: true } }),
        this.prisma.whatsAppMessageLog.findFirst({ where: { workspaceId, direction: 'OUTBOUND' }, orderBy: { createdAt: 'desc' }, select: { status: true, error: true } }),
      ]);
      checks.push(webhookCheck(lastInbound?.createdAt ?? null));
      checks.push(repliesCheck(lastOutbound));
    }
    const aiCount = await this.prisma.aiProviderConfig.count({ where: { workspaceId, isEnabled: true } });
    checks.push(aiCount > 0 ? { key: 'AI', level: 'OK' } : { key: 'AI', level: 'WARN', detail: 'No AI provider: messages that record something cannot become drafts' });
    const link = await this.prisma.whatsAppLink.findUnique({ where: { workspaceId_userId: { workspaceId, userId } } });
    checks.push(link?.verifiedAt ? { key: 'MY_LINK', level: 'OK', detail: link.phoneE164 } : { key: 'MY_LINK', level: 'INFO', detail: 'Your phone is not linked yet' });
    checks.push(
      this.media.voiceEnabled ? { key: 'VOICE', level: 'OK' } : { key: 'VOICE', level: 'INFO', detail: 'Voice notes are off (no speech-to-text key on the server)' },
    );
    return { status: overallStatus(checks), checkedAt: new Date().toISOString(), checks };
  }

  /** Looks up the business phone number with the stored token — proves Meta is reachable and the token is accepted. */
  private async probeGraph(config: WhatsAppConfig): Promise<{ ok: true; verifiedName?: string } | { ok: false; httpStatus?: number; message: string }> {
    try {
      const response = await fetch(`${await this.platformSettings.whatsappGraphBase()}/${encodeURIComponent(config.phoneNumberId)}?fields=display_phone_number,verified_name`, {
        headers: { authorization: `Bearer ${this.encryption.decrypt(config.accessTokenEncrypted)}` },
        signal: AbortSignal.timeout(10_000),
      });
      const body = (await response.json().catch(() => null)) as { verified_name?: string; error?: { message?: string } } | null;
      if (!response.ok) return { ok: false, httpStatus: response.status, message: body?.error?.message ?? response.statusText };
      return { ok: true, verifiedName: body?.verified_name };
    } catch (error) {
      return { ok: false, message: (error as Error).message };
    }
  }

  /** Sends a text reply through the Graph API and records the outcome. Never throws. */
  private async reply(config: WhatsAppConfig, toE164: string, body: string): Promise<void> {
    let status: 'SENT' | 'FAILED' = 'SENT';
    let error: string | undefined;
    try {
      const response = await fetch(`${await this.platformSettings.whatsappGraphBase()}/${encodeURIComponent(config.phoneNumberId)}/messages`, {
        method: 'POST',
        headers: { authorization: `Bearer ${this.encryption.decrypt(config.accessTokenEncrypted)}`, 'content-type': 'application/json' },
        body: JSON.stringify({ messaging_product: 'whatsapp', to: toE164.replace(/^\+/, ''), type: 'text', text: { body: body.slice(0, 4000) } }),
        signal: AbortSignal.timeout(GRAPH_TIMEOUT_MS),
      });
      if (!response.ok) {
        status = 'FAILED';
        const details = (await response.json().catch(() => null)) as { error?: { message?: string } } | null;
        error = `Graph API ${response.status}: ${details?.error?.message ?? response.statusText}`;
      }
    } catch (e) {
      status = 'FAILED';
      error = `Could not reach WhatsApp: ${(e as Error).message}`;
    }
    await this.prisma.whatsAppMessageLog.create({
      data: { workspaceId: config.workspaceId, direction: 'OUTBOUND', phoneE164: toE164, body: body.slice(0, 2000), status, error: error?.slice(0, 500) },
    });
  }
}
