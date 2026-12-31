# Turkey Traveler app

Flutter client for a multilingual travel guide to Türkiye. The app is built around feature folders and Riverpod providers. Drift stores downloaded city guides in SQLite; Mapbox stores offline map regions on-device.

## Requirements

- Flutter 3.50.x stable and Dart 3.12 or later.
- Android Studio with Android SDK 36 for Android builds.
- Xcode 26 or later for iOS distribution.
- A running Turkey Traveler API (see the sibling `turkey_traveler_api` repository).
- A Mapbox public access token for interactive maps and offline map tiles.
- A Mapbox secret `Downloads:Read` token to resolve the Android Maps SDK dependency during Android builds.

The Mapbox Flutter plugin currently requires iOS 14 or later, so the native setup uses iOS 14 even though the original brief requested iOS 13. Do not lower the deployment target while this plugin is in use.

## First setup

Native project files are generated from Flutter's platform templates by the bootstrap script, then configured for Android API 36, Android debug-only local HTTP, iOS 14, permissions, and the privacy manifest:

```bash
bash tool/bootstrap_platforms.sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
```

The generated Drift file `lib/core/offline/database.g.dart` is intentionally produced by build_runner. Keep the generated file in the checkout after generation for local builds.

## Run locally

Start the API and seed it first. On an Android emulator, the default API URL reaches the host at `10.0.2.2:3000`:

```bash
flutter run \
  --dart-define=API_BASE_URL=http://10.0.2.2:3000/api \
  --dart-define=MAPBOX_ACCESS_TOKEN=YOUR_PUBLIC_MAPBOX_TOKEN
```

For iOS Simulator or a physical device, use an HTTPS development tunnel or a reachable HTTPS API URL. The release Android manifest blocks cleartext traffic; only debug builds allow the emulator's local HTTP endpoint. `API_BASE_URL` must include `/api`.

Mapbox access tokens are public client tokens. Restrict them to the app's bundle identifiers and required Maps SDK scopes. Never put Gemini, iyzico, or Google TTS credentials in `--dart-define` or the Flutter source.

For Android builds, add the Mapbox secret download token to your **global** Gradle properties file (`%USERPROFILE%\.gradle\gradle.properties` on Windows or `~/.gradle/gradle.properties` on macOS/Linux):

```properties
MAPBOX_DOWNLOADS_TOKEN=YOUR_SECRET_DOWNLOADS_READ_TOKEN
```

The bootstrap script configures the authenticated Mapbox Maven repository to read this Gradle property. Keep the secret token out of the repository and out of the APK; the public maps token is supplied separately with `--dart-define`.

## Features

- Email and password account creation, consent, profile, sign-out, secure token storage, and access-token refresh.
- Camera-based landmark recognition and price reading through the API, with device TTS fallback.
- Mapbox maps, place/category/price/rating filters, and saved offline city content and map regions.
- Booking creation followed by iyzico proxy payment and 3D Secure in a WebView.
- Voice-to-text translator using on-device speech recognition and API translation.
- Cached TRY exchange rates and a category/price-level price estimate.
- Emergency location handoff and embassy details from the API.
- Arabic and Persian RTL layout, with ARB catalogs for Arabic, English, Russian, German, Persian, Chinese, Spanish, and French.

## Configuration and external services

Configure the backend before using AI or payment screens. AI and payment routes default to disabled. To enable them, set the API's `AI_ENABLED=true` and/or `PAYMENTS_ENABLED=true`, supply the corresponding backend secrets, and deploy it behind HTTPS. For 3D Secure, also define the app's public HTTPS `PAYMENT_CALLBACK_URL`:

```bash
flutter run \
  --dart-define=API_BASE_URL=https://api.example.org/api \
  --dart-define=MAPBOX_ACCESS_TOKEN=YOUR_PUBLIC_MAPBOX_TOKEN \
  --dart-define=PAYMENT_CALLBACK_URL=https://api.example.org/api/payment/iyzico/callback
```

The live public-transit route provider is not connected. The map explains that routes and fares must be confirmed with the local operator and provides Istanbulkart/Kentkart guidance. Mapbox offline regions require a token and can consume substantial storage. Cloud TTS is optional; without it, the app uses `flutter_tts`. Speech-recognition quality depends on the operating system's installed speech service.

The catalog contains 15 landmark records, not live hotel, restaurant, museum-ticket, or tour inventory. Booking totals are demo estimates calculated by the API; they are not supplier quotes or confirmed availability. A production operator must connect inventory, cancellation rules, tax handling, refunds, and customer support before taking real bookings. The price checker is a broad category and price-level heuristic, not a market-price feed.

## Tests and static checks

```bash
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
flutter analyze --fatal-infos
flutter test
flutter test integration_test
```

Tests cover the mocked AI response parser, currency conversion, booking state transitions, the landmark card in LTR and RTL, the SOS provider, and the booking-to-mocked-payment flow. The API's PostGIS nearby-search e2e test is in the sibling backend repository.

The booking integration test runs on an Android emulator or a connected device after the Mapbox download token is set: `flutter test integration_test/booking_flow_test.dart -d <device-id>`.

## Google Play release

1. Create a private upload keystore with `keytool`; keep it outside source control and backups under your control.
2. Copy `tool/key.properties.template` to `android/key.properties` and enter the local keystore path, alias, and passwords. `key.properties` is ignored by Git.
3. Set the production API, Mapbox token, and payment callback with `--dart-define` values or a protected build pipeline. Use HTTPS endpoints.
4. Build the signed Android App Bundle:

   ```bash
   flutter build appbundle --release \
     --dart-define=API_BASE_URL=https://api.example.org/api \
     --dart-define=MAPBOX_ACCESS_TOKEN=YOUR_PUBLIC_MAPBOX_TOKEN \
     --dart-define=PAYMENT_CALLBACK_URL=https://api.example.org/api/payment/iyzico/callback
   ```

5. Complete the Data safety form and publish a reachable privacy-policy URL. The starter copy in `lib/core/localization/l10n/` still needs the operator's legal name, retention periods, support contact, and legal review.

### Google Play Data safety draft mapping

Use this as the initial form mapping, then confirm every answer against the production API configuration, processor terms, and exact plugin versions before submission.

| Play Console category | Collected/shared | Purpose and handling |
| --- | --- | --- |
| Personal info: name, email, nationality, optional phone | Collected by the API and linked to the account. Email and buyer details are shared with iyzico when a payment is submitted. | Account access, profile, emergency mission lookup, and payment. Passwords are hashed; account and booking data remain in the API database until the operator's retention/deletion policy is applied. |
| Financial info: card number, expiry, CVC | Collected transiently at checkout and shared with the Turkey Traveler API and iyzico over HTTPS. The app and API do not persist card number or CVC. | Payment processing. iyzico retention and PCI handling are controlled by the merchant agreement and processor. |
| Personal info: passport/identity number and billing address | Collected for checkout, sent through the API, and shared with iyzico. | Payment-provider buyer requirements. Do not enable live payments until the merchant confirms the required fields and retention rules. |
| Location: precise location | Collected only when the user requests nearby search or SOS; sent to the API for that request and not stored by the API. | Nearby places and emergency response handoff. The user can deny location permission and choose a city where available. |
| Photos and videos | A selected/captured image is shared with the API and Gemini for landmark recognition or price reading; request images are not persisted by the API. | User-requested AI feature. |
| Other user-generated content: translation text | Recognized transcript text is sent to the API and Gemini for translation; raw microphone audio is processed on-device by speech recognition. When cloud audio guides are enabled, guide text is sent to Google Cloud Text-to-Speech. | User-requested translation and audio. Transcript requests are not persisted by the API. |
| App activity: bookings and payment status | Collected by the API and linked to the account. | Booking history, payment reconciliation, and customer support. The API stores booking dates, guest count, estimate, transaction status, and provider response metadata. |
| Audio files, contacts, health, messages, device identifiers, and advertising data | Not collected by the app as implemented. No ads or analytics SDK is included. | Verify the final dependency and Mapbox disclosures before submission; Mapbox map requests and de-identified usage telemetry are described in the in-app privacy screen. |

Account deletion is currently an operator-handled request, not an in-app control. Add a real support contact and operational deletion workflow before publication. The Data Safety form must match the actual deployed build and provider settings.

## App Store release

1. Open `ios/Runner.xcworkspace` in Xcode 26 or later, set the final bundle identifier, signing team, and version.
2. Audit the generated `ios/Runner/PrivacyInfo.xcprivacy` against the privacy manifests of the exact plugin versions shipped. The template declares account/contact data, requested precise location, photo processing, and required-reason APIs; it is a starting point and needs release review.
3. Archive with an iOS 26 SDK or later, then export/upload with Xcode or `tool/ExportOptions.plist.template` after replacing `YOUR_APPLE_TEAM_ID`.
4. Publish a privacy-policy URL and complete App Store privacy disclosures. Replace the placeholder screenshots before submission.

## Store assets

`store_assets/placeholders/` contains clearly labelled layout placeholders for iPhone 6.9-inch and 5.5-inch, Android phone, and Android tablet sizes. They are not captures of the running app and must be replaced with actual product screenshots before store submission.

## Privacy and payment handling

The client stores access and refresh tokens in platform secure storage and downloaded city content in Drift. It sends selected landmark/price images and translation text to the API for processing; the API does not persist those request bodies. Location is requested only for nearby search or SOS. Card fields are held only during checkout and sent to the authenticated API over HTTPS; the app and API do not store the card number or CVC. The API stores account, consent, booking, payment status, and provider response metadata.

This is a production-oriented starter, not a store-approved legal package. The operator must verify the final data disclosures, payment-provider merchant flow, foreign buyer field validation, Mapbox offline terms, and third-party SDK privacy manifests before launch.

English draft documents are in [`docs/PRIVACY_POLICY.md`](docs/PRIVACY_POLICY.md) and [`docs/TERMS_OF_SERVICE.md`](docs/TERMS_OF_SERVICE.md). They contain operator, contact, and retention placeholders and need legal review. Prepare and review an Arabic translation before public release; the other in-app policy strings are also starter summaries.
