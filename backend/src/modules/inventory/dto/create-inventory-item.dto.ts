import { IsOptional, IsString, Matches, MaxLength, MinLength } from 'class-validator';

export class CreateInventoryItemDto {
  @IsString()
  @MinLength(1)
  @MaxLength(100)
  name!: string;

  @IsString()
  @MinLength(1)
  @MaxLength(60)
  category!: string;

  @IsString()
  @Matches(/^\d{1,10}(\.\d{1,3})?$/, { message: 'quantity must be a decimal with up to 3 places' })
  quantity!: string;

  @IsString()
  @MaxLength(20)
  unit!: string;

  @IsOptional()
  @IsString()
  @Matches(/^\d{1,10}(\.\d{1,3})?$/, { message: 'lowStockThreshold must be a decimal with up to 3 places' })
  lowStockThreshold?: string;

  @IsOptional()
  @IsString()
  @MaxLength(500)
  notes?: string;
}
