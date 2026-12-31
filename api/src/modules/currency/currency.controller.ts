import { Controller, Get, Query } from '@nestjs/common';
import { Public } from '../../common/public.decorator.js';
import { CurrencyService } from './currency.service.js';
@Controller('currency')
export class CurrencyController {
  constructor(private readonly currency: CurrencyService) {}
  @Public() @Get('rates') rates(@Query('base') base?: string) { return this.currency.rates(base ?? 'USD'); }
}
