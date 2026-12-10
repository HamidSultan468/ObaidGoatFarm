import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import type { WhatsAppConfig } from '@prisma/client';
import { PlatformSettingsService } from '../platform/platform-settings.service.js';
import { EncryptionService } from '../../common/crypto/encryption.service.js';
import { MAX_UPLOAD_BYTES } from '../documents/file-type.util.js';

const GRAPH_TIMEOUT_MS = 20_000;
const STT_TIMEOUT_MS = 60_000;
/** WhatsApp voice notes are short; 16 MB is Meta's own audio limit. */
const MAX_AUDIO_BYTES = 16 * 1024 * 1024;

export class VoiceNotConfiguredError extends Error {
  constructor() {
    super('Speech-to-text is not configured (STT_API_KEY is empty)');
  }
}

/**
 * Media for WhatsApp messages: downloads an image or voice note from Meta's
 * Graph API (two steps: media id → short-lived URL → bytes, both with the
 * workspace's access token) and turns voice notes into text with an
 * OpenAI-compatible speech-to-text endpoint configured by STT_* env vars.
 */
@Injectable()
export class WhatsAppMediaService {
  private readonly stt: { apiUrl: string; apiKey: string; model: string } | null;

  constructor(
    private readonly encryption: EncryptionService,
    private readonly platformSettings: PlatformSettingsService,
    config: ConfigService,
  ) {
    this.stt = config.get<{ apiUrl: string; apiKey: string; model: string } | null>('stt') ?? null;
  }

  get voiceEnabled(): boolean {
    return this.stt !== null;
  }

  async download(config: WhatsAppConfig, mediaId: string, maxBytes = MAX_UPLOAD_BYTES): Promise<{ buffer: Buffer; mimeType: string }> {
    const token = this.encryption.decrypt(config.accessTokenEncrypted);
    const metaResponse = await fetch(`${await this.platformSettings.whatsappGraphBase()}/${encodeURIComponent(mediaId)}`, {
      headers: { authorization: `Bearer ${token}` },
      signal: AbortSignal.timeout(GRAPH_TIMEOUT_MS),
    });
    if (!metaResponse.ok) throw new Error(`Graph API ${metaResponse.status} while looking up media`);
    const meta = (await metaResponse.json()) as { url?: string; mime_type?: string; file_size?: number };
    if (!meta.url) throw new Error('Graph API returned no media URL');
    if (meta.file_size && meta.file_size > maxBytes) throw new Error(`File is too large (max ${Math.round(maxBytes / 1_048_576)} MB)`);

    const fileResponse = await fetch(meta.url, { headers: { authorization: `Bearer ${token}` }, signal: AbortSignal.timeout(GRAPH_TIMEOUT_MS) });
    if (!fileResponse.ok) throw new Error(`Media download failed (${fileResponse.status})`);
    const buffer = Buffer.from(await fileResponse.arrayBuffer());
    if (buffer.length === 0) throw new Error('Downloaded file is empty');
    if (buffer.length > maxBytes) throw new Error(`File is too large (max ${Math.round(maxBytes / 1_048_576)} MB)`);
    return { buffer, mimeType: meta.mime_type ?? 'application/octet-stream' };
  }

  downloadVoice(config: WhatsAppConfig, mediaId: string) {
    return this.download(config, mediaId, MAX_AUDIO_BYTES);
  }

  /** Voice note bytes → text. Urdu, Roman Urdu and English are all accepted by Whisper-style models without a language hint. */
  async transcribe(audio: Buffer, mimeType: string): Promise<string> {
    if (!this.stt) throw new VoiceNotConfiguredError();
    const form = new FormData();
    const extension = mimeType.includes('ogg') ? 'ogg' : mimeType.includes('mpeg') ? 'mp3' : mimeType.includes('mp4') || mimeType.includes('aac') ? 'm4a' : 'ogg';
    form.append('file', new Blob([new Uint8Array(audio)], { type: mimeType.split(';')[0] }), `voice.${extension}`);
    form.append('model', this.stt.model);
    const response = await fetch(this.stt.apiUrl, {
      method: 'POST',
      headers: { authorization: `Bearer ${this.stt.apiKey}` },
      body: form,
      signal: AbortSignal.timeout(STT_TIMEOUT_MS),
    });
    if (!response.ok) throw new Error(`Speech-to-text failed (${response.status})`);
    const result = (await response.json()) as { text?: string };
    const text = result.text?.trim();
    if (!text) throw new Error('Speech-to-text returned no text');
    return text;
  }
}
