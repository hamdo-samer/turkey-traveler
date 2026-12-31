import { IsBase64, IsIn, IsNumber, IsOptional, IsString, Max, MaxLength, Min } from 'class-validator';
export class LandmarkDto {
  @IsBase64() @MaxLength(16_000_000) imageBase64!: string;
  @IsIn(['ar','en','ru','de','fa','zh','es','fr']) language!: string;
  @IsOptional() @IsNumber() @Min(-90) @Max(90) lat?: number;
  @IsOptional() @IsNumber() @Min(-180) @Max(180) lng?: number;
}
export class TtsDto {
  @IsString() @MaxLength(5000) text!: string;
  @IsIn(['ar','en','ru','de','fa','zh','es','fr']) language!: string;
}
export class TranslateDto {
  @IsString() @MaxLength(5000) text!: string;
  @IsIn(['tr','ar','en','ru','de','fa','zh','es','fr']) sourceLanguage!: string;
  @IsIn(['tr','ar','en','ru','de','fa','zh','es','fr']) targetLanguage!: string;
}
export class PriceScanDto {
  @IsBase64() @MaxLength(16_000_000) imageBase64!: string;
  @IsOptional() @IsString() @MaxLength(8) currency = 'TRY';
  @IsOptional() @IsIn(['hotel','restaurant','activity','landmark']) category?: string;
  @IsOptional() @IsNumber() @Min(1) @Max(4) priceLevel?: number;
}
