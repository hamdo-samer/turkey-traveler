import 'package:dio/dio.dart';
import '../constants/app_constants.dart';
import '../services/secure_store.dart';
class ApiClient {
  ApiClient._() {
    dio = Dio(BaseOptions(baseUrl: AppConstants.apiBaseUrl, connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 35), sendTimeout: const Duration(seconds: 25), headers: {'Accept': 'application/json'}));
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) async {
      final token = await SecureStore.accessToken();
      if (token != null && token.isNotEmpty) options.headers['Authorization'] = 'Bearer $token';
      handler.next(options);
    }, onError: (error, handler) async {
      final request = error.requestOptions;
      if (error.response?.statusCode != 401 || request.extra['didRefresh'] == true || request.path.endsWith('/auth/refresh')) {
        handler.next(error);
        return;
      }
      final refresh = await SecureStore.refreshToken();
      if (refresh == null || refresh.isEmpty) { handler.next(error); return; }
      try {
        final response = await Dio(BaseOptions(baseUrl: AppConstants.apiBaseUrl, connectTimeout: const Duration(seconds: 10)))
          .post<Map<String,dynamic>>('/auth/refresh', data: {'refreshToken': refresh});
        final payload = response.data!;
        final access = payload['accessToken'] as String;
        final rotated = payload['refreshToken'] as String;
        await SecureStore.saveTokens(access, rotated);
        request.extra['didRefresh'] = true;
        request.headers['Authorization'] = 'Bearer $access';
        handler.resolve(await dio.fetch(request));
      } catch (_) {
        await SecureStore.clear();
        handler.next(error);
      }
    }));
  }
  static final ApiClient instance = ApiClient._();
  late final Dio dio;
}
