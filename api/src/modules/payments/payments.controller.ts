import { Body, Controller, Get, Param, Post, Query, Req } from '@nestjs/common';
import type { Request } from 'express';
import { CurrentUser } from '../../common/current-user.decorator.js';
import type { AuthUser } from '../../common/current-user.decorator.js';
import { Public } from '../../common/public.decorator.js';
import { IyzicoCallbackDto, ProxyPaymentDto } from './payment.dto.js';
import { PaymentsService } from './payments.service.js';
@Controller('payment')
export class PaymentsController {
  constructor(private readonly payments: PaymentsService) {}
  @Get('client-ip') clientIp(@Req() req: Request) { return { ip: (req.socket.remoteAddress ?? '').replace(/^::ffff:/, '') }; }
  @Post('create') create(@CurrentUser() u: AuthUser, @Body() b: ProxyPaymentDto, @Req() req: Request) { return this.payments.create(u.sub,b,false,req.socket.remoteAddress ?? ''); }
  @Post('3ds/init') init(@CurrentUser() u: AuthUser, @Body() b: ProxyPaymentDto, @Req() req: Request) { return this.payments.create(u.sub,b,true,req.socket.remoteAddress ?? ''); }
  @Post('3ds/complete') complete(@CurrentUser() u: AuthUser, @Body() b: ProxyPaymentDto) { return this.payments.complete(u.sub,b); }
  @Get('installments') installments(@Query() q: ProxyPaymentDto) { return this.payments.installments(q); }
  @Get('status/:id') status(@CurrentUser() u: AuthUser, @Param('id') id: string) { return this.payments.status(u.sub,id); }
  @Public() @Post('iyzico/callback') callback(@Body() body: IyzicoCallbackDto) {
    return this.payments.callback(body);
  }
}
