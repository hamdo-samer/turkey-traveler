# Turkey Traveler Privacy Policy (Draft)

**Effective date:** [DATE]  
**Service operator:** [LEGAL ENTITY NAME]  
**Contact:** [PRIVACY CONTACT EMAIL]  
**Public policy URL:** [PRIVACY POLICY URL]

This draft describes the data flows implemented in the Turkey Traveler mobile app and API. Replace every bracketed field, confirm the production configuration and processor terms, and obtain legal review before publishing. The app does not currently provide in-app account deletion; publish a working request process and deletion procedure before launch.

## Information we handle

- **Account details:** name, email, password hash, preferred language, nationality, and optional phone number. The API uses these to authenticate you, maintain your profile, and select emergency mission information.
- **Location:** precise coordinates are sent to the API only when you request nearby places or SOS help. The API uses them to answer that request and does not save them in its application database. Mapbox map views make map requests and may send de-identified usage data under its own service terms.
- **Photos:** a photo you choose for landmark recognition or price reading is sent to our API and then to Google's Gemini service for processing. The API does not save the image request.
- **Translation text:** speech recognition runs on your device. If you ask for translation, the recognized text is sent to our API and Google's Gemini service. The API does not save the translation request. Raw microphone audio is not sent to our API by this feature.
- **Audio-guide text:** when cloud TTS is enabled, the generated guide text is sent to Google Cloud Text-to-Speech and the generated audio is returned to the app. Raw microphone audio is not sent for this feature.
- **Payment and billing details:** when you start checkout, card number, expiry, CVC, cardholder name, billing address, phone, passport/identity number, email, IP address, and purchase details pass through our API to iyzico. The app and API do not store card number or CVC. The API stores booking records, payment status, the provider transaction reference, and limited provider response metadata. iyzico handles payment information under its own terms and the merchant agreement.
- **Booking details:** booking type, selected place, date, guest count, estimated TRY amount, and payment status are stored with your account to provide booking history and reconcile payments.
- **Offline content:** downloaded guides are stored in a local SQLite database and offline map tiles are stored by Mapbox on your device.

We do not include advertising or analytics SDKs in this starter. Before release, the operator must review the exact dependency versions and complete the applicable store privacy disclosures for all third-party SDKs.

## How information is used and shared

We use information to provide account access, nearby search, emergency handoff, AI recognition and translation, currency/price features, booking history, and payment processing. We share request data with the service needed for the feature: Google for Gemini requests, Google Cloud Text-to-Speech when enabled, Mapbox for maps/offline tiles, and iyzico for payments. We do not sell personal information. These providers may process information under their own terms and the operator's service agreements.

## Retention

Account, booking, consent, and payment metadata are retained in the API database until the operator applies its documented retention schedule or processes a valid deletion request. The operator must publish the applicable retention periods before launch. AI images, translation requests, and location requests are not saved by the API application, although service providers or infrastructure may process them under their own terms. Card number and CVC are not stored by the app or API. Offline guides and map tiles remain on the device until app data is cleared or the relevant offline content is removed.

## Your choices and requests

You may deny camera, microphone, or location permissions; some related features will then be unavailable. You may sign out to remove locally stored session tokens. To request access, correction, or deletion of account information, contact [PRIVACY CONTACT EMAIL] and include the account email and request details. The operator must verify the requester and complete its published deletion workflow. Do not publish this draft until that contact and workflow exist.

## Security and international processing

Production app/API traffic must use HTTPS. Access tokens are kept in platform secure storage, passwords are stored as bcrypt hashes, and refresh tokens are stored as hashes. Information may be processed in countries where the operator or its providers run infrastructure. The operator must document applicable transfer safeguards and processor contracts for its actual deployment.

## Children

Turkey Traveler is designed for travelers and is not directed to children. A parent or guardian who believes a child provided account information should contact [PRIVACY CONTACT EMAIL]. The operator must define and apply an age policy before release.

## Changes and contact

We may update this policy when the service or its providers change. The operator should publish the revised policy and effective date at [PRIVACY POLICY URL]. Privacy questions: [PRIVACY CONTACT EMAIL].

## Localization

This draft is in English. Prepare and review an Arabic translation before release, and ensure the privacy policy is available in the languages and jurisdictions the service supports.
