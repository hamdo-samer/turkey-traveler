# Turkey Traveler API

NestJS API for the Turkey Traveler Flutter client. It uses PostgreSQL 17 with PostGIS, Prisma migrations, JWT access/refresh tokens, a Gemini server-side proxy, optional Google Cloud TTS, cached exchange rates, emergency mission contacts, and an iyzico proxy flow.

## Requirements

- Node.js 22.12 or later and npm.
- Docker with Compose for the local PostgreSQL 17 + PostGIS database.
- API credentials for the external features you enable. No real credentials are included here.

## Local setup

From this repository directory:

```bash
Copy-Item .env.example .env
docker compose up -d db
npm install
npm run prisma:generate
npm run db:migrate
npm run db:seed
npm run start:dev
```

The API listens on port `3000`, with the `/api` prefix. `docker compose up --build` starts the database and API container and applies migrations on API startup; seed the database separately with `npm run db:seed` inside the API container or run the local commands above.

Use distinct random values of at least 32 characters for `JWT_ACCESS_SECRET` and `JWT_REFRESH_SECRET`. The sample database credentials are for local development only. Do not publish `.env` or use the sample credentials in a deployed environment.

## Environment variables

| Variable | Purpose |
| --- | --- |
| `DATABASE_URL` | PostgreSQL connection string. |
| `JWT_ACCESS_SECRET`, `JWT_REFRESH_SECRET` | Separate signing keys for access and refresh tokens. |
| `JWT_ACCESS_TTL`, `JWT_REFRESH_TTL` | Token lifetimes (`15m` and `30d` by default). |
| `GEMINI_API_KEY`, `GEMINI_MODEL` | Backend-only AI landmark, translation, and price-reader access. |
| `GOOGLE_TTS_API_KEY` | Optional backend-only Cloud Text-to-Speech key. |
| `AI_ENABLED` | Set to `true` after configuring the AI credentials. Defaults to `false`. |
| `IYZICO_API_KEY`, `IYZICO_SECRET_KEY`, `IYZICO_BASE_URL` | iyzico sandbox or production credentials and host. |
| `IYZICO_CALLBACK_URL` | Public HTTPS callback URL, `/api/payment/iyzico/callback`. |
| `PAYMENTS_ENABLED` | Set to `true` only after configuring the iyzico merchant account and callback. Defaults to `false`. |
| `EXCHANGE_RATES_URL` | Exchange-rate source URL; service cache duration is one hour. |
| `CORS_ORIGINS` | Comma-separated allowed browser origins. Native apps do not use browser CORS. |
| `APP_PUBLIC_URL` | Public application URL for deployment configuration. |

The model/key examples are placeholders. Add real secrets in a secret manager or deployment environment, never in Flutter, source control, or a checked-in `.env` file.

## Routes

- `POST /api/auth/signup`, `POST /api/auth/login`, `POST /api/auth/refresh`; `GET /api/auth/me` and `POST /api/auth/logout` require a bearer access token.
- `GET /api/places`, `GET /api/places/nearby`, `GET /api/places/:id` return translated catalog content. Nearby search uses indexed `ST_DWithin` on the PostGIS geography column.
- `POST /api/ai/landmark`, `/api/ai/translate`, `/api/ai/price`, and `/api/ai/tts` are authenticated and require `AI_ENABLED=true` for AI-backed work.
- `GET /api/currency/rates?base=USD` is public and cached for one hour.
- `GET /api/offline/:city` returns the selected language's city guide and Turkish phrases.
- `POST /api/bookings` and `GET /api/bookings` require authentication.
- Payment proxy routes under `/api/payment` require authentication except the provider callback. The server signs provider requests, validates iyzico HMAC signatures on successful payment responses and the 3DS callback, and changes a booking to confirmed only after provider success.
- `POST /api/emergency/sos` requires authentication and returns local emergency numbers and the seeded mission contact for the user's nationality.

All protected endpoints are guarded by JWT. Request DTOs use class-validator whitelisting. Passwords are bcrypt hashes; refresh tokens are stored only as SHA-256 digests and rotated at refresh.

## Database and sample data

The SQL migration creates the prompt's tables and constraints, with `password_hash`, `refresh_token_hash`, and `consented_at` added to support login, token rotation, and consent records. It creates the PostGIS extension and a GiST index on `places.location`, plus the city/category index.

`npm run db:seed` adds 15 real landmark names across Istanbul, Antalya, Cappadocia, and Trabzon. Each has localized titles and descriptions in Arabic, English, Russian, German, Persian, Chinese, Spanish, and French. It adds eight embassy/consulate contacts with official-source URLs recorded in `emergency_numbers.source`. Mission details can change; the seed is a reference snapshot and must be checked against each official mission before travelers rely on it.

Mission source references in the seed:

- [United States travel information for Türkiye](https://travel.state.gov/en/international-travel/travel-advisories/turkey.html)
- [UK Consulate General Istanbul](https://www.gov.uk/world/organisations/british-consulate-general-istanbul)
- [German mission in Türkiye](https://tuerkei.diplo.de/tr-de/vertretungen/botschaft/1513984-1513984)
- [Russian consular offices in Türkiye](https://www.kdmid.ru/docs/turkey/russian-consular-offices/)
- [French embassy directory entry](https://lannuaire.service-public.gouv.fr/ambassades/eedb188a-ba70-4ec9-8b15-c02d06ab74fb)
- [Saudi Embassy in Türkiye](https://tr.saudiembassy.sa/ar/Pages/default.aspx)
- [Iran mission listing from Türkiye's Foreign Ministry](https://cd.mfa.gov.tr/mission/MissionDetail?CountryId=150042)
- [Chinese mission in Türkiye](https://www.mfa.gov.cn/eng/zwjg/zglsg/2491_665346/202407/t20240709_11450799.html)

## Checks

```bash
npm install
npx prisma generate
npm test
npx prisma migrate deploy
npm run test:e2e
```

The e2e suite requires a running PostgreSQL 17 + PostGIS database. GitHub Actions runs unit tests and the spatial e2e test against a PostGIS service.

## Deployment

The Dockerfile builds the NestJS app and runs migrations on container start. Deploy the API behind a TLS reverse proxy, restrict network access to PostgreSQL, set allowed browser origins, use separate production secrets, configure health checks and backups, and supply production AI/payment credentials via a secret manager. The payment client IP endpoint and payment route read the direct socket peer; configure any trusted reverse proxy deliberately so the address passed to iyzico is the real client address.

For sandbox testing, set `PAYMENTS_ENABLED=true`, add iyzico sandbox credentials, configure a publicly reachable HTTPS callback, and use the provider's published test cards. Before production, verify iyzico 3DS callback data and foreign-buyer requirements against the merchant account; do not treat a browser redirect by itself as payment confirmation.

## Known limits before launch

- The catalog is a landmark seed, not a hotel/restaurant/tour supplier feed. Booking prices are API-side estimates by booking type, price level, and guest count; they do not represent inventory, tax, availability, cancellation rights, or a supplier quote.
- No live transit routing provider is integrated. The app displays localized public-transit modes and Istanbulkart/Kentkart card guidance.
- Mission selection uses the seeded mission contact per nationality; it does not calculate nearest-consulate distance because the requested schema has no mission coordinates. Verify the mission city, address, phone, and emergency numbers at deployment.
- SMS delivery, push notifications, real-time supplier inventory, refunds, and customer-support/account-deletion workflows need an operator/provider integration.
- Price-fairness ranges are broad hard-coded category/price-level heuristics, not verified live market averages.
- Cloud TTS is optional. The Flutter client falls back to the device TTS engine when no audio is configured or returned.
- The app's legal text and eight-language UI copy are starter content. Have the legal operator add its legal identity, support contact, retention policy, and translated legal terms before store release.
