import { IsString, Matches, MaxLength, MinLength } from 'class-validator';

const DECIMAL_PATTERN = /^\d+(\.\d{1,4})?$/;

export class InvoiceItemDto {
  @IsString()
  @MinLength(1)
  @MaxLength(300)
  description!: string;

  @IsString()
  @Matches(DECIMAL_PATTERN, { message: 'quantity must be a positive decimal string' })
  quantity!: string;

  @IsString()
  @Matches(DECIMAL_PATTERN, { message: 'unitPrice must be a positive decimal string' })
  unitPrice!: string;
}
