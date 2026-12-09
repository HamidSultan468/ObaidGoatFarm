import { IsOptional, IsString, Matches, MaxLength, MinLength } from 'class-validator';

const DECIMAL_PATTERN = /^\d+(\.\d{1,4})?$/;

export class RecordHouseholdIncomeDto {
  /** Which Household CASH/BANK account received the money. */
  @IsString()
  @MinLength(1)
  toAccountId!: string;

  /** Which Household INCOME category account to credit. */
  @IsString()
  @MinLength(1)
  incomeAccountId!: string;

  @IsString()
  @Matches(DECIMAL_PATTERN, { message: 'amount must be a positive decimal string, e.g. "1250.00"' })
  amount!: string;

  @IsOptional()
  @IsString()
  @MaxLength(500)
  memo?: string;
}
