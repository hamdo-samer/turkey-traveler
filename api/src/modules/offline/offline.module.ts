import { Module } from '@nestjs/common';
import { PlacesModule } from '../places/places.module.js';
import { OfflineController } from './offline.controller.js';
import { OfflineService } from './offline.service.js';
@Module({ imports: [PlacesModule], controllers: [OfflineController], providers: [OfflineService] })
export class OfflineModule {}
