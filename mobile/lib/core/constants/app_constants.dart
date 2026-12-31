class AppConstants {
  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:3000/api');
  static const mapboxAccessToken = String.fromEnvironment('MAPBOX_ACCESS_TOKEN');
  static const appName = 'Turkey Traveler';
  static const supportedLanguageCodes = ['ar','en','ru','de','fa','zh','es','fr'];
  static const cities = ['Istanbul','Antalya','Cappadocia','Trabzon'];
}
