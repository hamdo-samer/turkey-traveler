import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:turkey_traveler_app/features/ai_lens/data/ai_landmark_service.dart';

void main() {
  test('parses a mocked landmark response', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://test.invalid'));
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) => handler.resolve(Response(
      requestOptions: options,
      data: {'name':'Hagia Sophia','historical_summary':'A historic monument.','visiting_tips':'Arrive early.','nearby_recommendations':['Blue Mosque','Basilica Cistern','Topkapi Palace']},
    ))));
    final service = AiLandmarkService(dio);
    final result = await service.identify(imageBytes: [1,2,3], language: 'en');
    expect(result.name, 'Hagia Sophia');
    expect(result.nearbyRecommendations, hasLength(3));
  });

  test('rejects an invalid mocked payload', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://test.invalid'));
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) => handler.resolve(Response(requestOptions: options, data: {'name':'Only a name'}))));
    expect(() => AiLandmarkService(dio).identify(imageBytes: [1], language: 'en'), throwsA(isA<AiLandmarkException>()));
  });
}
