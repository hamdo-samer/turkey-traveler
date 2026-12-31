import { Body, Controller, Post } from '@nestjs/common';
import { CurrentUser } from '../../common/current-user.decorator.js';
import type { AuthUser } from '../../common/current-user.decorator.js';
import { EmergencyService } from './emergency.service.js';
import { SosDto } from './emergency.dto.js';
@Controller('emergency')
export class EmergencyController {
  constructor(private readonly emergency: EmergencyService) {}
  @Post('sos') sos(@CurrentUser() u: AuthUser, @Body() b: SosDto) { return this.emergency.sos(u.sub,b); }
}
