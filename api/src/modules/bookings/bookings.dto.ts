import { Type } from 'class-transformer';
import { IsDateString, IsIn, IsInt, IsUUID, Max, Min } from 'class-validator';
export class CreateBookingDto {
  @IsUUID() placeId!: string;
  @IsIn(['hotel','table','ticket']) bookingType!: string;
  @IsDateString() checkInDate!: string;
  @Type(() => Number) @IsInt() @Min(1) @Max(20) guestsCount!: number;
}
