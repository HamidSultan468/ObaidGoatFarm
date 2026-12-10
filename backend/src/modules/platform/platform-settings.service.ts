import { BadRequestException, Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { EncryptionService } from '../../common/crypto/encryption.service.js';
import { PrismaService } from '../../prisma/prisma.service.js';

/** The app's leather colours (ChawliThemeVariant in the Flutter app). */
export const THEMES = ['emerald', 'onyx', 'walnut'];

/** What the Super Admin may set for the whole platform (D082). */
export const PLATFORM_SETTINGS = {
  AI_ANTHROPIC_API_KEY: { label: 'Default AI key', secret: true, valid: (v: string) => /^[A-Za-z0-9_-]{20,300}$/.test(v) },
  AI_ANTHROPIC_MODEL: { label: 'Default AI model', secret: false, valid: (v: string) => /^claude-[a-z0-9.-]{3,60}$/.test(v) },
  WHATSAPP_GRAPH_VERSION: { label: 'WhatsApp Graph API version', secret: false, valid: (v: string) => /^v\d{1,2}\.\d{1,2}$/.test(v) },
  APP_THEME: { label: 'App theme for all clients', secret: false, valid: (v: string) => THEMES.includes(v) },
  APP_THEME_FORCE: { label: 'Force the theme on every client', secret: false, valid: (v: string) => v === '1' || v === '0' },
} as const;

export type PlatformSettingKey = keyof typeof PLATFORM_SETTINGS;

export const isSettingKey = (key: string): key is PlatformSettingKey => key in PLATFORM_SETTINGS;

/** `••••abcd`: only the last 4 characters of a secret are ever shown. */
export const maskSecret = (value: string) => `••••${value.slice(-4)}`;

/**
 * Platform-wide settings (D082). Secrets are encrypted at rest and shown only
 * masked; everything is read fresh so a change applies at once.
 */
@Injectable()
export class PlatformSettingsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly encryption: EncryptionService,
    private readonly config: ConfigService,
  ) {}

  /** The plain value of a setting, or null when the Super Admin has not set it. */
  async get(key: PlatformSettingKey): Promise<string | null> {
    const row = await this.prisma.platformSetting.findUnique({ where: { key } });
    if (!row) return null;
    return row.isSecret ? this.encryption.decrypt(row.value) : row.value;
  }

  async set(key: string, value: string, userId: string) {
    if (!isSettingKey(key)) throw new BadRequestException('Unknown setting');
    const spec = PLATFORM_SETTINGS[key];
    const trimmed = value.trim();
    if (!spec.valid(trimmed)) throw new BadRequestException('Invalid value for this setting');
    const stored = spec.secret ? this.encryption.encrypt(trimmed) : trimmed;
    await this.prisma.platformSetting.upsert({
      where: { key },
      create: { key, value: stored, isSecret: spec.secret, updatedByUserId: userId },
      update: { value: stored, isSecret: spec.secret, updatedByUserId: userId },
    });
    return this.describeOne(key);
  }

  async clear(key: string) {
    if (!isSettingKey(key)) throw new BadRequestException('Unknown setting');
    await this.prisma.platformSetting.deleteMany({ where: { key } });
    return this.describeOne(key);
  }

  private async describeOne(key: PlatformSettingKey) {
    const value = await this.get(key);
    const spec = PLATFORM_SETTINGS[key];
    return { key, label: spec.label, isSecret: spec.secret, isSet: value !== null, shown: value === null ? null : spec.secret ? maskSecret(value) : value };
  }

  /** Every setting, for the Super Admin panel (secrets masked). */
  async describe() {
    const keys = Object.keys(PLATFORM_SETTINGS) as PlatformSettingKey[];
    return Promise.all(keys.map((key) => this.describeOne(key)));
  }

  /** The default AI key and model for workspaces with no key of their own, or null. */
  async aiDefault(): Promise<{ apiKey: string; model: string } | null> {
    const apiKey = await this.get('AI_ANTHROPIC_API_KEY');
    if (!apiKey) return null;
    return { apiKey, model: (await this.get('AI_ANTHROPIC_MODEL')) ?? 'claude-sonnet-5-5' };
  }

  /** Base URL of Meta's Graph API: the Super Admin's version if set, else the server's own. */
  async whatsappGraphBase(): Promise<string> {
    const version = (await this.get('WHATSAPP_GRAPH_VERSION')) ?? this.config.get<string>('whatsappGraphVersion') ?? 'v21.0';
    return `https://graph.facebook.com/${version}`;
  }

  /** What every client app asks for after sign-in: the platform theme and whether it is forced. */
  async appConfig() {
    const theme = await this.get('APP_THEME');
    return { theme, forceTheme: (await this.get('APP_THEME_FORCE')) === '1' };
  }
}
