import { IsString, MinLength } from 'class-validator';

export class MarkInvoicePaidDto {
  /** Which CASH/BANK account received the payment. */
  @IsString()
  @MinLength(1)
  toAccountId!: string;
}
