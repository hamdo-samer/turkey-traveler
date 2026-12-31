import { Body, Controller, Get, Post } from '@nestjs/common';
import { CurrentUser } from '../../common/current-user.decorator.js';
import type { AuthUser } from '../../common/current-user.decorator.js';
import { Public } from '../../common/public.decorator.js';
import { AuthService } from './auth.service.js';
import { LoginDto, RefreshDto, SignupDto } from './auth.dto.js';
@Controller('auth')
export class AuthController {
  constructor(private readonly auth: AuthService) {}
  @Public() @Post('signup') signup(@Body() body: SignupDto) { return this.auth.register(body); }
  @Public() @Post('login') login(@Body() body: LoginDto) { return this.auth.login(body); }
  @Public() @Post('refresh') refresh(@Body() body: RefreshDto) { return this.auth.refresh(body.refreshToken); }
  @Get('me') me(@CurrentUser() user: AuthUser) { return this.auth.profile(user.sub); }
  @Post('logout') logout(@CurrentUser() user: AuthUser) { return this.auth.logout(user.sub); }
}
