import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service.js';
@Injectable()
export class BookingsService {
  constructor(private readonly db: PrismaService) {}
  async create(userId: string, input: { placeId: string; bookingType: string; checkInDate: string; guestsCount: number }) {
    const date = new Date(`${input.checkInDate}T00:00:00.000Z`);
    if (Number.isNaN(date.getTime()) || date < new Date(new Date().toISOString().slice(0,10))) throw new BadRequestException('Choose today or a future date');
    const place = await this.db.place.findUnique({ where: { id: input.placeId }, select: { id: true, category: true, priceLevel: true } });
    if (!place) throw new NotFoundException('Place not found');
    const expectedCategory = input.bookingType === 'hotel' ? 'hotel' : input.bookingType === 'table' ? 'restaurant' : ['landmark','activity'].includes(place.category) ? place.category : null;
    if (!expectedCategory || place.category !== expectedCategory) throw new BadRequestException('Booking type is not available for this place');
    const unit = input.bookingType === 'hotel' ? 1800 : input.bookingType === 'table' ? 700 : 250;
    const total = unit * (place.priceLevel ?? 2) * input.guestsCount;
    return this.db.booking.create({ data: { userId, placeId: place.id, bookingType: input.bookingType,
      checkInDate: date, guestsCount: input.guestsCount, totalPriceTry: total.toFixed(2), status: 'pending' },
      include: { place: { include: { translations: { where: { languageCode: 'en' }, take: 1 } } } } });
  }
  list(userId: string) { return this.db.booking.findMany({ where: { userId }, orderBy: { createdAt: 'desc' }, include: { place: { include: { translations: { take: 1 } } }, payments: true } }); }
}
