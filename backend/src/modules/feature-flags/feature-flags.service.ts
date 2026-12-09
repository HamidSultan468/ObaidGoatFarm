import { BadRequestException, Injectable } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service.js';

/** Toggleable modules — each key matches a sidebar module id the Flutter app checks before showing that item. New installs get all of them on by default (never break an existing workspace). */
export const FEATURE_FLAG_KEYS = ['crops', 'inventory', 'milk_records', 'household_accounts', 'ai_assistant', 'weather'] as const;

@Injectable()
export class FeatureFlagsService {
  constructor(private readonly prisma: PrismaService) {}

  /** Lazily seeds every known flag at `enabled: true` the first time a workspace's flags are read, so an existing workspace is never missing a row for a flag added later. */
  async listForWorkspace(workspaceId: string) {
    const existing = await this.prisma.featureFlag.findMany({ where: { workspaceId } });
    const existingKeys = new Set(existing.map((f) => f.key));
    const missing = FEATURE_FLAG_KEYS.filter((key) => !existingKeys.has(key));
    if (missing.length > 0) {
      await this.prisma.featureFlag.createMany({
        data: missing.map((key) => ({ workspaceId, key, enabled: true })),
        skipDuplicates: true,
      });
    }
    return this.prisma.featureFlag.findMany({ where: { workspaceId }, orderBy: { key: 'asc' } });
  }

  async setFlag(workspaceId: string, key: string, enabled: boolean) {
    if (!(FEATURE_FLAG_KEYS as readonly string[]).includes(key)) {
      throw new BadRequestException(`Unknown feature flag: ${key}`);
    }
    return this.prisma.featureFlag.upsert({
      where: { workspaceId_key: { workspaceId, key } },
      create: { workspaceId, key, enabled },
      update: { enabled },
    });
  }
}
