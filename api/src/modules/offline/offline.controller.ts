import { Controller, Get, Param, Query } from '@nestjs/common';
import { Public } from '../../common/public.decorator.js';
import { PlacesService } from '../places/places.service.js';
import { OfflineService } from './offline.service.js';
@Controller('offline')
export class OfflineController {
  constructor(private readonly offline: OfflineService, private readonly places: PlacesService) {}
  @Public() @Get('cities') cities() { return this.offline.cities(); }
  @Public() @Get(':city') async pack(@Param('city') city: string, @Query('language') language = 'en') {
    const landmarks = await this.places.list({ city, category: 'landmark', language } as never);
    return this.offline.pack(city, landmarks as Record<string, unknown>[]);
  }
}
