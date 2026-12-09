import { TipCategory } from '@prisma/client';
import { IsBoolean, IsEnum, IsOptional, IsString, IsUrl, MaxLength, MinLength } from 'class-validator';

export class UpdateTipDto {
  @IsOptional()
  @IsEnum(TipCategory)
  category?: TipCategory;

  @IsOptional()
  @IsString()
  @MinLength(1)
  @MaxLength(140)
  title?: string;

  @IsOptional()
  @IsString()
  @MinLength(1)
  @MaxLength(600)
  body?: string;

  @IsOptional()
  @IsUrl()
  imageUrl?: string;

  @IsOptional()
  @IsUrl()
  readMoreUrl?: string;

  @IsOptional()
  @IsBoolean()
  isActive?: boolean;
}
