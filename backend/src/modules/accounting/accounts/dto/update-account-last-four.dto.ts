import { IsOptional, IsString, Matches, ValidateIf } from 'class-validator';

/** `lastFour: null` (or omitted) clears the saved digits. */
export class UpdateAccountLastFourDto {
  @IsOptional()
  @ValidateIf((_, value) => value !== null)
  @IsString()
  @Matches(/^\d{4}$/, { message: 'lastFour must be exactly 4 digits' })
  lastFour?: string | null;
}
