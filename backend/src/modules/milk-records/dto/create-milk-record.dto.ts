import { IsDateString, IsOptional, IsString, IsUUID, Matches, MaxLength } from 'class-validator';

export class CreateMilkRecordDto {
  @IsUUID()
  animalId!: string;

  @IsDateString()
  recordDate!: string;

  /** Liters, up to 2 decimal places — exact decimal string, never a float. */
  @IsString()
  @Matches(/^\d{1,8}(\.\d{1,2})?$/, { message: 'quantityL must be a decimal with up to 2 places' })
  quantityL!: string;

  @IsOptional()
  @IsString()
  @MaxLength(500)
  notes?: string;
}
