import { Controller, Get, Param, Query } from '@nestjs/common';
import { Public } from '../../common/public.decorator.js';
import { ListPlacesDto, NearbyDto } from './places.dto.js';
import { PlacesService } from './places.service.js';
@Controller('places')
export class PlacesController {
  constructor(private readonly places: PlacesService) {}
  @Public() @Get() list(@Query() query: ListPlacesDto) { return this.places.list(query); }
  @Public() @Get('nearby') nearby(@Query() query: NearbyDto) { return this.places.nearby(query); }
  @Public() @Get(':id') detail(@Param('id') id: string, @Query('language') language = 'en') { return this.places.detail(id, language); }
}
