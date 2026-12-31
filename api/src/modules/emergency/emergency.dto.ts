import { IsNumber, IsOptional, IsString, Length, Max, MaxLength, Min } from 'class-validator';
export class SosDto {
  @IsNumber() @Min(-90) @Max(90) lat!: number;
  @IsNumber() @Min(-180) @Max(180) lng!: number;
  @IsString() @Length(2,2) nationality!: string;
  @IsOptional() @IsString() @MaxLength(50) city?: string;
}
