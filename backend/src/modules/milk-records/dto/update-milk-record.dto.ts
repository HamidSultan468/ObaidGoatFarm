import { IsDateString, IsOptional, IsString, IsUUID, Matches, MaxLength } from 'class-validator';

/** Every field is optional: only what is sent changes. An empty `notes` clears the notes. */
export class UpdateMilkRecordDto {
  @IsOptional()
  @IsUUID()
  animalId?: string;

  @IsOptional()
  @IsDateString()
  recordDate?: string;

  /** Liters, up to 2 decimal places: an exact decimal string, never a float. */
  @IsOptional()
  @IsString()
  @Matches(/^\d{1,8}(\.\d{1,2})?$/, { message: 'quantityL must be a decimal with up to 2 places' })
  quantityL?: string;

  @IsOptional()
  @IsString()
  @MaxLength(500)
  notes?: string;
}
