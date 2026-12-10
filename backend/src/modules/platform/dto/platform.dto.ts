import { IsDateString, IsEmail, IsIn, IsOptional, IsString, IsUUID, MaxLength, MinLength } from 'class-validator';

export class CreateLicenseDto {
  @IsString()
  @MinLength(1)
  @MaxLength(120)
  clientName!: string;

  @IsOptional()
  @IsEmail()
  contactEmail?: string;

  /** The client's workspace (the licence closes it when blocked or expired). */
  @IsOptional()
  @IsUUID()
  workspaceId?: string;

  @IsOptional()
  @IsIn(['ACTIVE', 'BLOCKED'])
  status?: 'ACTIVE' | 'BLOCKED';

  @IsDateString()
  expiresAt!: string;

  @IsOptional()
  @IsString()
  @MaxLength(500)
  notes?: string;
}

export class UpdateLicenseDto {
  @IsOptional()
  @IsString()
  @MinLength(1)
  @MaxLength(120)
  clientName?: string;

  @IsOptional()
  @IsEmail()
  contactEmail?: string;

  @IsOptional()
  @IsUUID()
  workspaceId?: string;

  @IsOptional()
  @IsIn(['ACTIVE', 'BLOCKED'])
  status?: 'ACTIVE' | 'BLOCKED';

  @IsOptional()
  @IsDateString()
  expiresAt?: string;

  @IsOptional()
  @IsString()
  @MaxLength(500)
  notes?: string;
}

export class SetPlatformSettingDto {
  @IsString()
  @MinLength(1)
  @MaxLength(400)
  value!: string;
}
