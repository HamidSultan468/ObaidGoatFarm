import { Type } from 'class-transformer';
import { ArrayMinSize, IsArray, IsBoolean, IsDateString, IsOptional, IsString, MaxLength, ValidateNested } from 'class-validator';
import { InvoiceItemDto } from './invoice-item.dto.js';

export class CreateInvoiceDto {
  @IsOptional()
  @IsString()
  contactId?: string;

  /** Auto-generated if omitted. */
  @IsOptional()
  @IsString()
  @MaxLength(50)
  invoiceNumber?: string;

  @IsDateString()
  issueDate!: string;

  @IsOptional()
  @IsDateString()
  dueDate?: string;

  @IsOptional()
  @IsString()
  @MaxLength(500)
  notes?: string;

  /** Which INCOME account to credit once issued (e.g. Sales Income). Required only when `issueNow` is true. */
  @IsOptional()
  @IsString()
  incomeAccountId?: string;

  /** False saves a DRAFT (no ledger posting yet); true posts it to the real ledger immediately. */
  @IsOptional()
  @IsBoolean()
  issueNow?: boolean;

  @IsArray()
  @ArrayMinSize(1)
  @ValidateNested({ each: true })
  @Type(() => InvoiceItemDto)
  items!: InvoiceItemDto[];
}
