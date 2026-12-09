import { IsString, Matches, MaxLength } from 'class-validator';

export const BRANDING_SLOTS = ['logo', 'hero', 'goat', 'crops'] as const;
export type BrandingSlot = (typeof BRANDING_SLOTS)[number];

/** One picture may be at most 1 MB (the app shrinks pictures before uploading). */
export const MAX_BRANDING_BYTES = 1024 * 1024;

export class SetMonogramDto {
  /** Up to three letters or digits; an empty string clears the monogram. */
  @IsString()
  @MaxLength(3)
  @Matches(/^[\p{L}\p{N}]*$/u, { message: 'Monogram may only contain letters and digits' })
  monogram!: string;
}
