import { CropStatus } from '@prisma/client';
import { IsDateString, IsEnum, IsIn, IsOptional, IsString, IsUUID, Matches, MaxLength, MinLength } from 'class-validator';
import { AREA_UNITS } from '../../land/area.util.js';

export class CreateCropDto {
  @IsString()
  @MinLength(1)
  @MaxLength(80)
  name!: string;

  @IsOptional()
  @IsUUID()
  landParcelId?: string;

  @IsString()
  @Matches(/^\d{1,10}(\.\d{1,4})?$/, { message: 'areaValue must be a decimal with up to 4 places' })
  areaValue!: string;

  @IsIn(AREA_UNITS)
  areaUnit!: string;

  @IsOptional()
  @IsEnum(CropStatus)
  status?: CropStatus;

  @IsOptional()
  @IsDateString()
  plantedDate?: string;

  @IsOptional()
  @IsDateString()
  expectedHarvestDate?: string;

  @IsOptional()
  @IsString()
  @MaxLength(1000)
  notes?: string;
}
