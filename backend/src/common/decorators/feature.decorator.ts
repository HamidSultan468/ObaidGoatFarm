import { SetMetadata } from '@nestjs/common';

/**
 * Per-member feature permissions (D079): beyond the role, an owner or admin
 * can turn any of these off for a member. Owners and admins always keep all.
 */
export const APP_FEATURES = ['GOAT_FARM', 'AGRICULTURE', 'INVENTORY', 'LAND', 'ACCOUNTS', 'REPORTS', 'BACKUP', 'SETTINGS'] as const;
export type AppFeature = (typeof APP_FEATURES)[number];

export const FEATURE_KEY = 'appFeature';

/**
 * Marks a controller (or one handler) as part of [feature]. WorkspaceGuard
 * refuses the request with "No permission" when that feature is turned off
 * for the calling member.
 */
export const Feature = (feature: AppFeature) => SetMetadata(FEATURE_KEY, feature);

/** The message every blocked request answers with (the app shows it in the member's language). */
export const NO_PERMISSION_MESSAGE = 'No permission: this feature is turned off for you';
