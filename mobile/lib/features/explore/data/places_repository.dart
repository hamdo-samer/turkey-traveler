import '../../../core/network/api_client.dart';
import 'package:dio/dio.dart';
import '../domain/place.dart';
typedef OfflinePackReader = Future<Map<String,dynamic>?> Function(String city);
class PlacesRepository {
  PlacesRepository(this._api, {OfflinePackReader? offlinePackReader}) : _offlinePackReader = offlinePackReader;
  final ApiClient _api;
  final OfflinePackReader? _offlinePackReader;
  Future<List<Place>> list({String? city, String? category, String language = 'en'}) async {
    try {
      final response = await _api.dio.get<List<dynamic>>('/places', queryParameters: {
        if (city != null) 'city': city, if (category != null) 'category': category, 'language': language,
      });
      return (response.data ?? []).whereType<Map<String, dynamic>>().map(Place.fromJson).toList();
    } on DioException {
      if (city == null || _offlinePackReader == null) rethrow;
      final pack = await _offlinePackReader(city);
      final landmarks = pack?['landmarks'];
      if (landmarks is! List) rethrow;
      return landmarks.whereType<Map<String,dynamic>>().map(Place.fromJson)
        .where((place) => category == null || place.category == category).toList();
    }
  }
  Future<List<Place>> nearby({required double lat, required double lng, String language = 'en', String? category}) async {
    final response = await _api.dio.get<List<dynamic>>('/places/nearby', queryParameters: {
      'lat': lat, 'lng': lng, 'radius': 5000, 'language': language, if (category != null) 'category': category,
    });
    return (response.data ?? []).whereType<Map<String, dynamic>>().map(Place.fromJson).toList();
  }
}
