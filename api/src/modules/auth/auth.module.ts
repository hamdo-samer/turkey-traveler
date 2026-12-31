import { Module } from '@nestjs/common';
import { APP_GUARD } from '@nestjs/core';
import { JwtModule } from '@nestjs/jwt';
import { AccessTokenGuard } from './auth.guard.js';
import { AuthController } from './auth.controller.js';
import { AuthService } from './auth.service.js';
@Module({ imports: [JwtModule.register({})], controllers: [AuthController], providers: [AuthService, AccessTokenGuard,
  { provide: APP_GUARD, useExisting: AccessTokenGuard }], exports: [AuthService] })
export class AuthModule {}
