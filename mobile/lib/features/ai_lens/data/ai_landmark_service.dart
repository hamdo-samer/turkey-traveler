import 'dart:convert';
import 'package:dio/dio.dart';
import '../domain/landmark_result.dart';
class AiLandmarkService {
  AiLandmarkService(this._dio);
  final Dio _dio;
  Future<LandmarkResult> identify({required List<int> imageBytes, required String language, double? latitude, double? longitude}) async {
    try {
      final response = await _dio.post<Map<String,dynamic>>('/ai/landmark', data: {
        'imageBase64': base64Encode(imageBytes), 'language': language, if (latitude != null) 'lat': latitude, if (longitude != null) 'lng': longitude,
      }, options: Options(sendTimeout: const Duration(seconds: 25), receiveTimeout: const Duration(seconds: 35)));
      final data = response.data;
      final nearby = data?['nearby_recommendations'];
      if (data == null ||
          data['name'] is! String ||
          data['historical_summary'] is! String ||
          data['visiting_tips'] is! String ||
          nearby is! List ||
          nearby.any((value) => value is! String)) {
        throw const FormatException('Invalid landmark data');
      }
      return LandmarkResult.fromJson(data);
    } on DioException catch (error) {
      if (error.type == DioExceptionType.connectionTimeout || error.type == DioExceptionType.receiveTimeout) {
        throw const AiLandmarkException('The landmark service timed out. Please try again.');
      }
      if (error.type == DioExceptionType.connectionError) throw const AiLandmarkException('No internet connection is available.');
      throw AiLandmarkException('Unable to identify this place. ${error.response?.statusCode == 403 ? 'Check camera permission.' : ''}');
    } on FormatException {
      throw const AiLandmarkException('The landmark service returned an unreadable answer.');
    }
  }
  Future<String?> audioGuide({required String text, required String language}) async {
    final response = await _dio.post<Map<String,dynamic>>('/ai/tts', data: {'text':text,'language':language});
    final encoded = response.data?['audioBase64'];
    return encoded is String && encoded.isNotEmpty ? encoded : null;
  }
}
class AiLandmarkException implements Exception {
  const AiLandmarkException(this.message);
  final String message;
  @override String toString() => message;
}
