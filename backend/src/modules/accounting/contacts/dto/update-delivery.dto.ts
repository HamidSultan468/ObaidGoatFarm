import { ContactDeliveryStatus } from '@prisma/client';
import { IsDateString, IsEnum, IsOptional } from 'class-validator';

/** Every field optional — mark delivered, or correct the dates. */
export class UpdateDeliveryDto {
  @IsOptional()
  @IsDateString()
  orderDate?: string;

  @IsOptional()
  @IsDateString()
  expectedDeliveryDate?: string;

  @IsOptional()
  @IsEnum(ContactDeliveryStatus)
  status?: ContactDeliveryStatus;
}
