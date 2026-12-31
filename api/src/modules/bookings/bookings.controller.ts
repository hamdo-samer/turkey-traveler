import { Body, Controller, Get, Post } from '@nestjs/common';
import { CurrentUser } from '../../common/current-user.decorator.js';
import type { AuthUser } from '../../common/current-user.decorator.js';
import { BookingsService } from './bookings.service.js';
import { CreateBookingDto } from './bookings.dto.js';
@Controller('bookings')
export class BookingsController {
  constructor(private readonly bookings: BookingsService) {}
  @Get() list(@CurrentUser() user: AuthUser) { return this.bookings.list(user.sub); }
  @Post() create(@CurrentUser() user: AuthUser, @Body() body: CreateBookingDto) { return this.bookings.create(user.sub, body); }
}
