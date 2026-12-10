import { IsDateString, IsIn, IsISO8601, IsOptional, IsString, IsUUID, Matches, MaxLength, MinLength } from 'class-validator';

const QUANTITY = /^\d{1,8}(\.\d{1,2})?$/;

/** A feeding: one goat ([animalId]) or a named group ([groupName]) — exactly one of the two. */
export class CreateFeedLogDto {
  @IsDateString()
  logDate!: string;

  @IsOptional()
  @IsUUID()
  animalId?: string;

  @IsOptional()
  @IsString()
  @MinLength(1)
  @MaxLength(80)
  groupName?: string;

  @IsString()
  @MinLength(1)
  @MaxLength(80)
  feedType!: string;

  /** Kilograms, up to 2 decimal places — exact decimal string, never a float. */
  @IsString()
  @Matches(QUANTITY, { message: 'quantityKg must be a decimal with up to 2 places' })
  quantityKg!: string;

  @IsString()
  @MinLength(1)
  @MaxLength(80)
  givenBy!: string;

  @IsOptional()
  @IsString()
  @MaxLength(500)
  notes?: string;
}

/** Every field optional; the same rules as on create. */
export class UpdateFeedLogDto {
  @IsOptional()
  @IsDateString()
  logDate?: string;

  @IsOptional()
  @IsUUID()
  animalId?: string | null;

  @IsOptional()
  @IsString()
  @MaxLength(80)
  groupName?: string | null;

  @IsOptional()
  @IsString()
  @MinLength(1)
  @MaxLength(80)
  feedType?: string;

  @IsOptional()
  @IsString()
  @Matches(QUANTITY, { message: 'quantityKg must be a decimal with up to 2 places' })
  quantityKg?: string;

  @IsOptional()
  @IsString()
  @MinLength(1)
  @MaxLength(80)
  givenBy?: string;

  @IsOptional()
  @IsString()
  @MaxLength(500)
  notes?: string | null;
}

export class ListFeedLogsQueryDto {
  @IsOptional()
  @IsUUID()
  animalId?: string;

  @IsOptional()
  @IsISO8601()
  from?: string;

  @IsOptional()
  @IsISO8601()
  to?: string;
}

export class FeedSummaryQueryDto extends ListFeedLogsQueryDto {
  @IsOptional()
  @IsIn(['day', 'week'])
  by?: 'day' | 'week';
}
