import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { AiModule } from './modules/ai/ai.module.js';
import { AuthModule } from './modules/auth/auth.module.js';
import { BookingsModule } from './modules/bookings/bookings.module.js';
import { CurrencyModule } from './modules/currency/currency.module.js';
import { EmergencyModule } from './modules/emergency/emergency.module.js';
import { OfflineModule } from './modules/offline/offline.module.js';
import { PaymentsModule } from './modules/payments/payments.module.js';
import { PlacesModule } from './modules/places/places.module.js';
import { PrismaModule } from './prisma/prisma.module.js';

@Module({
  imports: [ConfigModule.forRoot({ isGlobal: true }), PrismaModule, AuthModule, PlacesModule,
    AiModule, BookingsModule, PaymentsModule, EmergencyModule, CurrencyModule, OfflineModule],
})
export class AppModule {}
