import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service.js';
import { SosDto } from './emergency.dto.js';
@Injectable()
export class EmergencyService {
  constructor(private readonly db: PrismaService) {}
  async sos(userId: string, input: SosDto) {
    const user = await this.db.user.findUnique({ where: { id: userId }, select: { nationality: true } });
    const city = input.city ?? 'Istanbul';
    const contact = await this.db.emergencyContact.findFirst({ where: { countryCode: input.nationality, city }, orderBy: { city: 'asc' } })
      ?? await this.db.emergencyContact.findFirst({ where: { countryCode: input.nationality } });
    return { emergencyNumbers: { police: '155', ambulance: '112', generalEmergency: '112' },
      nationality: input.nationality || user?.nationality, nearestEmbassy: contact ?? null,
      location: { lat: input.lat, lng: input.lng }, smsConfigured: false,
      notice: 'Call 112 for an immediate emergency. Embassy details are informational; verify current details with the official mission.' };
  }
}
