import { IsString, MinLength } from 'class-validator';

export class IssueInvoiceDto {
  /** Which INCOME account to credit (e.g. Sales Income). */
  @IsString()
  @MinLength(1)
  incomeAccountId!: string;
}
