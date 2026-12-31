import { IsOptional, IsString, MaxLength, Matches, IsNumber, Min, Max } from 'class-validator';
export class ProxyPaymentDto {
  @IsOptional() request?: Record<string, any>;
  @IsOptional() @IsString() orderId?: string;
  @IsOptional() @IsString() @MaxLength(100) conversationId?: string;
  @IsOptional() @IsNumber() @Min(1) @Max(12) installment?: number;
  @IsOptional() card?: Record<string, unknown>;
  @IsOptional() buyer?: Record<string, unknown>;
  @IsOptional() @IsString() @MaxLength(128) transactionId?: string;
  @IsOptional() callbackData?: Record<string, unknown>;
  @IsOptional() @IsString() @MaxLength(20) binNumber?: string;
  @IsOptional() @IsNumber() @Min(1) amount?: number;
}
export class IyzicoCallbackDto {
  @IsOptional() @IsString() @MaxLength(128) paymentId?: string;
  @IsOptional() @IsString() @MaxLength(128) conversationId?: string;
  @IsOptional() @IsString() @MaxLength(4000) conversationData?: string;
  @IsOptional() @IsString() @MaxLength(20) status?: string;
  @IsOptional() @IsString() @MaxLength(128) signature?: string;
  @IsOptional() @IsString() @MaxLength(128) authCode?: string;
  @IsOptional() @IsString() @MaxLength(128) hostReference?: string;
  @IsOptional() @IsString() @MaxLength(8) mdStatus?: string;
  @IsOptional() @IsString() @MaxLength(20) phase?: string;
}
