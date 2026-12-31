import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/services/location_service.dart';
import '../../../core/localization/locale_provider.dart';
import '../../offline/data/offline_providers.dart';
import '../domain/place.dart';
import 'places_repository.dart';
final placesRepositoryProvider = Provider((ref) => PlacesRepository(ApiClient.instance,
  offlinePackReader: (city) => ref.read(offlinePackRepositoryProvider).read(city)));
final cityPlacesProvider = FutureProvider.family<List<Place>, String>((ref, city) =>
  ref.watch(placesRepositoryProvider).list(city: city, language: ref.watch(languageCodeProvider)));
final languageCodeProvider = Provider<String>((ref) => ref.watch(localeProvider).languageCode);
final nearbyPlacesProvider = FutureProvider<List<Place>>((ref) async {
  final position = await LocationService().currentPosition();
  if (position == null) return ref.watch(placesRepositoryProvider).list(language: ref.watch(languageCodeProvider));
  return ref.watch(placesRepositoryProvider).nearby(lat: position.latitude, lng: position.longitude, language: ref.watch(languageCodeProvider));
});
