# Turkey Traveler

**Flutter · Riverpod · NestJS · Prisma · PostGIS** &nbsp; | &nbsp; [العربية](README.ar.md) · [Mobile setup](mobile/README.md) · [API setup](api/README.md)

A multilingual guide for exploring Türkiye. Travelers can browse places, keep city information available offline and follow bookings from a mobile app. A NestJS API handles the shared data and optional service integrations.

| Area | Code |
| --- | --- |
| Mobile features and navigation | [Flutter features](mobile/lib/features) · [App entry](mobile/lib/main.dart) |
| Languages and layout | [Translation resources](mobile/lib/core/localization/l10n) |
| Places, bookings and service integrations | [NestJS modules](api/src/modules) |
| Data model and migrations | [Prisma schema](api/prisma/schema.prisma) · [Migrations](api/prisma/migrations) |

## Start locally

Set up the [API](api/README.md) first. Use a local database and replace every sample secret in `api/.env.example` before starting the server. For a local client, follow the [mobile instructions](mobile/README.md) and configure the API URL for your emulator or device.

```sh
cd api
npm ci
npm run prisma:generate
npm test
```

The mobile app uses generated translations. Run `flutter pub get` and `flutter gen-l10n` in `mobile` after changing language resources. Regenerate the Android Gradle wrapper if needed. Keep database credentials, private service keys and local settings outside Git.

## Checked in this snapshot

The API passed 12 unit tests across five suites and a TypeScript check. Mobile source passed syntax and relative import checks. On-device navigation, offline maps, live provider calls, real payments and production deployment remain unverified. The legal documents under `mobile/docs` are development templates.
