import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fa.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fa'),
    Locale('fr'),
    Locale('ru'),
    Locale('zh'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Turkey Traveler'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'A little closer to Türkiye'**
  String get tagline;

  /// No description provided for @discover.
  ///
  /// In en, this message translates to:
  /// **'Discover Türkiye'**
  String get discover;

  /// No description provided for @todayPick.
  ///
  /// In en, this message translates to:
  /// **'TODAY’S PICK'**
  String get todayPick;

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get explore;

  /// No description provided for @map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get map;

  /// No description provided for @bookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get bookings;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @lens.
  ///
  /// In en, this message translates to:
  /// **'Landmark Lens'**
  String get lens;

  /// No description provided for @translator.
  ///
  /// In en, this message translates to:
  /// **'Translator'**
  String get translator;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @emergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency SOS'**
  String get emergency;

  /// No description provided for @nearby.
  ///
  /// In en, this message translates to:
  /// **'Places near you'**
  String get nearby;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @popularCities.
  ///
  /// In en, this message translates to:
  /// **'Choose a city'**
  String get popularCities;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Recognize a landmark'**
  String get takePhoto;

  /// No description provided for @cameraHint.
  ///
  /// In en, this message translates to:
  /// **'Take a photo to learn about a place'**
  String get cameraHint;

  /// No description provided for @playAudio.
  ///
  /// In en, this message translates to:
  /// **'Play audio guide'**
  String get playAudio;

  /// No description provided for @stopAudio.
  ///
  /// In en, this message translates to:
  /// **'Stop audio'**
  String get stopAudio;

  /// No description provided for @visitingTips.
  ///
  /// In en, this message translates to:
  /// **'Visiting tips'**
  String get visitingTips;

  /// No description provided for @nearbyRecommendations.
  ///
  /// In en, this message translates to:
  /// **'Nearby recommendations'**
  String get nearbyRecommendations;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signUp;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @nationality.
  ///
  /// In en, this message translates to:
  /// **'Nationality code (e.g. US)'**
  String get nationality;

  /// No description provided for @consent.
  ///
  /// In en, this message translates to:
  /// **'I agree to the privacy policy and data processing terms.'**
  String get consent;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @terms.
  ///
  /// In en, this message translates to:
  /// **'Terms of service'**
  String get terms;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @sendSos.
  ///
  /// In en, this message translates to:
  /// **'Send emergency location'**
  String get sendSos;

  /// No description provided for @sosNotice.
  ///
  /// In en, this message translates to:
  /// **'If you are in immediate danger, call 112. The app will share your location with the emergency service.'**
  String get sosNotice;

  /// No description provided for @downloadPack.
  ///
  /// In en, this message translates to:
  /// **'Download city pack'**
  String get downloadPack;

  /// No description provided for @packSaved.
  ///
  /// In en, this message translates to:
  /// **'City pack saved for offline use'**
  String get packSaved;

  /// No description provided for @translate.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get translate;

  /// No description provided for @startListening.
  ///
  /// In en, this message translates to:
  /// **'Start speaking'**
  String get startListening;

  /// No description provided for @stopListening.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get stopListening;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @convert.
  ///
  /// In en, this message translates to:
  /// **'Convert'**
  String get convert;

  /// No description provided for @bookNow.
  ///
  /// In en, this message translates to:
  /// **'Book now'**
  String get bookNow;

  /// No description provided for @guests.
  ///
  /// In en, this message translates to:
  /// **'Guests'**
  String get guests;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectDate;

  /// No description provided for @createBooking.
  ///
  /// In en, this message translates to:
  /// **'Continue to payment'**
  String get createBooking;

  /// No description provided for @paymentDisabledOffline.
  ///
  /// In en, this message translates to:
  /// **'Payment is unavailable offline'**
  String get paymentDisabledOffline;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @unknownError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get unknownError;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'You’re offline. Saved guides are still available.'**
  String get offlineBanner;

  /// No description provided for @hotel.
  ///
  /// In en, this message translates to:
  /// **'Hotel'**
  String get hotel;

  /// No description provided for @restaurant.
  ///
  /// In en, this message translates to:
  /// **'Restaurant'**
  String get restaurant;

  /// No description provided for @activity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activity;

  /// No description provided for @landmark.
  ///
  /// In en, this message translates to:
  /// **'Landmark'**
  String get landmark;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search places'**
  String get search;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No places found.'**
  String get noResults;

  /// No description provided for @heardText.
  ///
  /// In en, this message translates to:
  /// **'What you said'**
  String get heardText;

  /// No description provided for @translatedText.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get translatedText;

  /// No description provided for @sourceLanguage.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get sourceLanguage;

  /// No description provided for @targetLanguage.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get targetLanguage;

  /// No description provided for @priceReader.
  ///
  /// In en, this message translates to:
  /// **'Price checker'**
  String get priceReader;

  /// No description provided for @scanPrice.
  ///
  /// In en, this message translates to:
  /// **'Scan a price'**
  String get scanPrice;

  /// No description provided for @priceFairness.
  ///
  /// In en, this message translates to:
  /// **'Price comparison is an estimate based on the place’s price level.'**
  String get priceFairness;

  /// No description provided for @privacyBody.
  ///
  /// In en, this message translates to:
  /// **'We use account details to provide sign-in and booking features, and location only when you request nearby search or emergency help. AI photos and transcripts are sent to our API for processing. Payment card details are sent securely to the payment processor and are not stored by the app. You can request account deletion by contacting the service operator. Update this draft with your legal entity and data retention details before release.'**
  String get privacyBody;

  /// No description provided for @termsBody.
  ///
  /// In en, this message translates to:
  /// **'Turkey Traveler provides travel information, automated translations and AI-generated landmark descriptions for convenience. Details may be incomplete or out of date. Emergency services are reached through local phone numbers; the app is not a substitute for emergency responders. Booking availability and prices must be confirmed by the relevant provider. Use this draft only after legal review and publication of the operator’s contact details.'**
  String get termsBody;

  /// No description provided for @transitTitle.
  ///
  /// In en, this message translates to:
  /// **'Public transit'**
  String get transitTitle;

  /// No description provided for @transitModes.
  ///
  /// In en, this message translates to:
  /// **'Metro • Tram • Metrobus • Ferry'**
  String get transitModes;

  /// No description provided for @transitNotice.
  ///
  /// In en, this message translates to:
  /// **'Live transit routing needs a local data provider. Check current routes and fares with the operator.'**
  String get transitNotice;

  /// No description provided for @istanbulkartTips.
  ///
  /// In en, this message translates to:
  /// **'Istanbulkart: buy and top up at station machines or authorized kiosks.'**
  String get istanbulkartTips;

  /// No description provided for @kentkartTips.
  ///
  /// In en, this message translates to:
  /// **'Kentkart and other local payment options vary by city; confirm at the station.'**
  String get kentkartTips;

  /// No description provided for @convertTo.
  ///
  /// In en, this message translates to:
  /// **'Convert to'**
  String get convertTo;

  /// No description provided for @rateDate.
  ///
  /// In en, this message translates to:
  /// **'Rate update'**
  String get rateDate;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get allCategories;

  /// No description provided for @minPriceLevel.
  ///
  /// In en, this message translates to:
  /// **'Price level'**
  String get minPriceLevel;

  /// No description provided for @minRating.
  ///
  /// In en, this message translates to:
  /// **'Minimum rating'**
  String get minRating;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get phone;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @mapPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Mapbox map views may send map requests and de-identified usage data to Mapbox. Use the map attribution control to change telemetry preferences.'**
  String get mapPrivacyNote;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'de',
    'en',
    'es',
    'fa',
    'fr',
    'ru',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fa':
      return AppLocalizationsFa();
    case 'fr':
      return AppLocalizationsFr();
    case 'ru':
      return AppLocalizationsRu();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
