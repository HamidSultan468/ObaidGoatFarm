import { AreaUnit } from '@prisma/client';
import { IsDateString, IsEnum, IsIn, IsOptional, IsString, IsUUID, Matches, MaxLength, MinLength } from 'class-validator';

const MONEY = /^\d{1,14}(\.\d{1,2})?$/;
const MONEY_MESSAGE = 'must be a positive amount, e.g. "250000.00"';
const AREA = /^\d{1,12}(\.\d{1,4})?$/;

/** Fields every land template has: date, price, party, payment, papers. */
class LandDealBase {
  @IsDateString()
  dealDate!: string;

  /** Full price (buy / sell) or the lease rent for the period. */
  @IsString()
  @Matches(MONEY, { message: `price ${MONEY_MESSAGE}` })
  price!: string;

  /** The other party: an existing contact, or a new one made from [partyName]. */
  @IsOptional()
  @IsUUID()
  contactId?: string;

  @IsString()
  @MinLength(1)
  @MaxLength(120)
  partyName!: string;

  /** The cash or bank account the money moves through. */
  @IsUUID()
  paymentAccountId!: string;

  /** Paid / received now; the rest stays owed (payable / receivable). Defaults to the full price. */
  @IsOptional()
  @IsString()
  @Matches(MONEY, { message: `paidNow ${MONEY_MESSAGE}` })
  paidNow?: string;

  /** Registry / deed / agreement number. */
  @IsOptional()
  @IsString()
  @MaxLength(50)
  documentNumber?: string;

  @IsOptional()
  @IsString()
  @MaxLength(2000)
  notes?: string;
}

/** Fields of a parcel that a deal creates (buying, or leasing in new land). */
class NewParcelFields extends LandDealBase {
  @IsString()
  @MinLength(1)
  @MaxLength(120)
  name!: string;

  /** Khasra / khewat number. */
  @IsString()
  @MinLength(1)
  @MaxLength(80)
  surveyNumber!: string;

  @IsString()
  @Matches(AREA, { message: 'areaValue must be a positive decimal string, e.g. "12.5"' })
  areaValue!: string;

  @IsEnum(AreaUnit)
  areaUnit!: AreaUnit;

  @IsOptional()
  @IsString()
  @MaxLength(300)
  location?: string;
}

export class BuyLandDto extends NewParcelFields {}

export class SellLandDto extends LandDealBase {
  @IsUUID()
  parcelId!: string;
}

/**
 * OUT = our land given to someone (we receive rent); IN = someone's land
 * taken by us (we pay rent). Leasing out needs an existing parcel; leasing
 * in either names an existing parcel or the new parcel's fields.
 */
export class LeaseLandDto extends LandDealBase {
  @IsIn(['IN', 'OUT'])
  direction!: 'IN' | 'OUT';

  @IsOptional()
  @IsUUID()
  parcelId?: string;

  @IsDateString()
  leaseStartDate!: string;

  @IsDateString()
  leaseEndDate!: string;

  @IsOptional()
  @IsString()
  @MaxLength(2000)
  leaseTerms?: string;

  @IsOptional()
  @IsString()
  @MinLength(1)
  @MaxLength(120)
  name?: string;

  @IsOptional()
  @IsString()
  @MinLength(1)
  @MaxLength(80)
  surveyNumber?: string;

  @IsOptional()
  @IsString()
  @Matches(AREA, { message: 'areaValue must be a positive decimal string, e.g. "12.5"' })
  areaValue?: string;

  @IsOptional()
  @IsEnum(AreaUnit)
  areaUnit?: AreaUnit;

  @IsOptional()
  @IsString()
  @MaxLength(300)
  location?: string;
}
