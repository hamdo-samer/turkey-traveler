import '../../../core/network/api_client.dart';
import '../../../core/services/secure_store.dart';
class AuthSession {
  const AuthSession({required this.userId, required this.name, required this.email, required this.nationality,
    required this.preferredLanguage, required this.accessToken, required this.refreshToken});
  final String userId, name, email, nationality, preferredLanguage, accessToken, refreshToken;
  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>;
    return AuthSession(userId: user['id'] as String, name: user['name'] as String,
      email: user['email'] as String, nationality: user['nationality'] as String? ?? 'US',
      preferredLanguage: user['preferredLanguage'] as String? ?? 'en', accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String);
  }
}
class AuthRepository {
  AuthRepository(this._api);
  final ApiClient _api;
  Future<AuthSession> login(String email, String password) async {
    final r = await _api.dio.post<Map<String,dynamic>>('/auth/login', data: {'email':email,'password':password});
    final session = AuthSession.fromJson(r.data!); await SecureStore.saveTokens(session.accessToken,session.refreshToken); return session;
  }
  Future<AuthSession> signup({required String name, required String email, required String password,
    required String nationality, required String language, required bool consent, String? phone}) async {
    final r = await _api.dio.post<Map<String,dynamic>>('/auth/signup', data: {'name':name,'email':email,'password':password,
      'nationality':nationality,'preferredLanguage':language,'consent':consent,if(phone!=null&&phone.trim().isNotEmpty)'phone':phone.trim()});
    final session = AuthSession.fromJson(r.data!); await SecureStore.saveTokens(session.accessToken,session.refreshToken); return session;
  }
  Future<void> logout() async {
    try { await _api.dio.post('/auth/logout'); } catch (_) { /* Always clear local credentials when the device is offline. */ }
    finally { await SecureStore.clear(); }
  }
}
