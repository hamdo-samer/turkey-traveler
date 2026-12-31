import { Type } from 'class-transformer';
import { IsIn, IsNumber, IsOptional, IsString, Max, Min } from 'class-validator';
export class NearbyDto {
  @Type(() => Number) @IsNumber() @Min(-90) @Max(90) lat!: number;
  @Type(() => Number) @IsNumber() @Min(-180) @Max(180) lng!: number;
  @Type(() => Number) @IsOptional() @IsNumber() @Min(50) @Max(50000) radius = 5000;
  @IsOptional() @IsIn(['landmark','hotel','restaurant','activity']) category?: string;
  @IsOptional() @IsString() language = 'en';
}
export class ListPlacesDto {
  @IsOptional() @IsString() city?: string;
  @IsOptional() @IsIn(['landmark','hotel','restaurant','activity']) category?: string;
  @IsOptional() @IsIn(['ar','en','ru','de','fa','zh','es','fr']) language = 'en';
}
