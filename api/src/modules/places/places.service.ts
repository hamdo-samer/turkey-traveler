import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../../prisma/prisma.service.js';
import { ListPlacesDto, NearbyDto } from './places.dto.js';
@Injectable()
export class PlacesService {
  constructor(private readonly db: PrismaService) {}
  async nearby(q: NearbyDto) {
    const category = q.category ? Prisma.sql`AND p.category = ${q.category}` : Prisma.empty;
    return this.db.$queryRaw(Prisma.sql`
      SELECT p.id, p.category, p.city, p.rating, p.price_level AS "priceLevel", p.images_urls AS "imagesUrls",
             ST_Y(p.location::geometry) AS lat, ST_X(p.location::geometry) AS lng,
             t.title, t.description, t.historical_info AS "historicalInfo", t.visiting_tips AS "visitingTips",
             ST_Distance(p.location, ST_SetSRID(ST_MakePoint(${q.lng}, ${q.lat}),4326)::geography) AS distance_meters
      FROM places p
      LEFT JOIN place_translations t ON t.place_id=p.id AND t.language_code=${q.language}
      WHERE ST_DWithin(p.location, ST_SetSRID(ST_MakePoint(${q.lng}, ${q.lat}),4326)::geography, ${q.radius})
        ${category}
      ORDER BY distance_meters ASC LIMIT 100
    `);
  }
  async list(q: ListPlacesDto) {
    const city = q.city ? Prisma.sql`AND p.city ILIKE ${q.city}` : Prisma.empty;
    const category = q.category ? Prisma.sql`AND p.category = ${q.category}` : Prisma.empty;
    return this.db.$queryRaw(Prisma.sql`
      SELECT p.id,p.category,p.city,p.rating,p.price_level AS "priceLevel",p.images_urls AS "imagesUrls",
        ST_Y(p.location::geometry) AS lat,ST_X(p.location::geometry) AS lng,
        t.title,t.description,t.historical_info AS "historicalInfo",t.visiting_tips AS "visitingTips"
      FROM places p LEFT JOIN place_translations t ON t.place_id=p.id AND t.language_code=${q.language}
      WHERE true ${city} ${category} ORDER BY p.city,t.title LIMIT 200
    `);
  }
  async detail(id: string, language: string) {
    const rows = await this.db.$queryRaw(Prisma.sql`
      SELECT p.id,p.category,p.city,p.rating,p.price_level AS "priceLevel",p.images_urls AS "imagesUrls",
        ST_Y(p.location::geometry) AS lat,ST_X(p.location::geometry) AS lng,
        t.title,t.description,t.historical_info AS "historicalInfo",t.visiting_tips AS "visitingTips"
      FROM places p LEFT JOIN place_translations t ON t.place_id=p.id AND t.language_code=${language}
      WHERE p.id=${id}::uuid LIMIT 1`);
    return Array.isArray(rows) ? rows[0] ?? null : null;
  }
}
