import { IsString, MaxLength, MinLength } from 'class-validator';

export class SetLocationDto {
  @IsString()
  @MinLength(2)
  @MaxLength(120)
  location!: string;
}
