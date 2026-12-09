import { IsDateString } from 'class-validator';

export class CreateDeliveryDto {
  @IsDateString()
  orderDate!: string;

  @IsDateString()
  expectedDeliveryDate!: string;
}
