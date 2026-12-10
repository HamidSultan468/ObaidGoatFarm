import { IsEnum, IsOptional, IsString, Matches, MaxLength, MinLength } from 'class-validator';
import { AccountKind, AccountType } from '@prisma/client';

export class CreateAccountDto {
  @IsString()
  @MinLength(1)
  @MaxLength(20)
  @Matches(/^[A-Za-z0-9-]+$/, { message: 'code must be alphanumeric (hyphens allowed)' })
  code!: string;

  @IsString()
  @MinLength(1)
  @MaxLength(100)
  name!: string;

  @IsEnum(AccountType)
  type!: AccountType;

  @IsOptional()
  @IsEnum(AccountKind)
  kind?: AccountKind;

  /** Last 4 digits of the real bank account number (never the full number); only for bank accounts. */
  @IsOptional()
  @IsString()
  @Matches(/^\d{4}$/, { message: 'lastFour must be exactly 4 digits' })
  lastFour?: string;
}
