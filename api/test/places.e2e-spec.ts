import { INestApplication, ValidationPipe } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { randomUUID } from 'node:crypto';
import { AppModule } from '../src/app.module.js';
import { PrismaService } from '../src/prisma/prisma.service.js';

describe('GET /api/places/nearby (PostGIS)', () => {
  let app: INestApplication | undefined;
  let db: PrismaService | undefined;
  const near = randomUUID();
  const far = randomUUID();
  beforeAll(async () => {
    process.env.JWT_ACCESS_SECRET ??= 'test-access-secret-with-32-characters-minimum';
    process.env.JWT_REFRESH_SECRET ??= 'test-refresh-secret-with-32-characters-minimum';
    const module = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = module.createNestApplication();
    app.setGlobalPrefix('api'); app.useGlobalPipes(new ValidationPipe({ whitelist: true, transform: true, forbidNonWhitelisted: true }));
    await app.init(); db = app.get(PrismaService);
    await db.$executeRaw`INSERT INTO places (id,category,city,location) VALUES
      (${near}::uuid,'landmark','Test City',ST_SetSRID(ST_MakePoint(29.0002,41.0000),4326)::geography),
      (${far}::uuid,'landmark','Test City',ST_SetSRID(ST_MakePoint(29.2,41.0),4326)::geography)`;
  }, 60000);
  afterAll(async () => {
    if (db) await db.$executeRaw`DELETE FROM places WHERE id IN (${near}::uuid,${far}::uuid)`;
    await app?.close();
  }, 30000);
  it('returns places inside the requested radius and excludes those outside', async () => {
    const response = await request(app!.getHttpServer()).get('/api/places/nearby').query({ lat:41, lng:29, radius:100, language:'en' }).expect(200);
    const ids = (response.body as { id:string }[]).map(p => p.id);
    expect(ids).toContain(near);
    expect(ids).not.toContain(far);
  });
});
