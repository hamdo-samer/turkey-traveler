import { IsBoolean, IsEmail, IsIn, IsOptional, IsString, Length, Matches, MaxLength, MinLength } from 'class-validator';
export const LANGUAGES = ['ar','en','ru','de','fa','zh','es','fr'] as const;
export class SignupDto {
  @IsString() @MinLength(2) @MaxLength(100) name!: string;
  @IsEmail() @MaxLength(254) email!: string;
  @IsString() @MinLength(12) @MaxLength(128) password!: string;
  @IsString() @IsIn(LANGUAGES) preferredLanguage!: string;
  @IsString() @Length(2, 2) @Matches(/^[A-Z]{2}$/) nationality!: string;
  @IsOptional() @IsString() @MaxLength(32) phone?: string;
  @IsBoolean() consent!: boolean;
}
export class LoginDto { @IsEmail() email!: string; @IsString() password!: string; }
export class RefreshDto { @IsString() refreshToken!: string; }
