import { IsObject, IsOptional, IsString, MaxLength, MinLength } from 'class-validator';

export class CreateSavedReportDto {
  @IsString()
  @MinLength(1)
  @MaxLength(100)
  name!: string;

  @IsString()
  @MinLength(1)
  reportType!: string;

  @IsOptional()
  @IsObject()
  params?: Record<string, string>;
}
