import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../core/services/location_service.dart';
import '../../auth/data/auth_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SosResponse {
  const SosResponse({required this.emergencyNumbers, this.nearestEmbassy});
  final Map<String,dynamic> emergencyNumbers;
  final Map<String,dynamic>? nearestEmbassy;
  factory SosResponse.fromJson(Map<String,dynamic> json) => SosResponse(
    emergencyNumbers: Map<String,dynamic>.from(json['emergencyNumbers'] as Map),
    nearestEmbassy: json['nearestEmbassy'] is Map<String,dynamic> ? json['nearestEmbassy'] as Map<String,dynamic> : null);
}
abstract class EmergencyRepository { Future<SosResponse> send(); }
final emergencyServiceProvider = Provider<EmergencyRepository>((ref) => EmergencyService(ApiClient.instance.dio,
  LocationService(), () => ref.read(authControllerProvider)?.nationality));
class EmergencyService implements EmergencyRepository {
  EmergencyService(this._dio, this._location, this._nationality);
  final Dio _dio;
  final LocationService _location;
  final String? Function() _nationality;
  @override Future<SosResponse> send() async {
    final position = await _location.currentPosition();
    if (position == null) throw Exception('Allow location access to send emergency help.');
    final nationality = _nationality();
    if (nationality == null) throw Exception('Sign in to send your emergency details.');
    final response = await _dio.post<Map<String,dynamic>>('/emergency/sos', data: {
      'lat': position.latitude, 'lng': position.longitude, 'nationality': nationality,
    });
    return SosResponse.fromJson(response.data!);
  }
}
