import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/services/secure_store.dart';
import '../data/auth_repository.dart';
final authRepositoryProvider = Provider((ref) => AuthRepository(ApiClient.instance));
final authControllerProvider = NotifierProvider<AuthController, AuthSession?>(AuthController.new);
class AuthController extends Notifier<AuthSession?> {
  @override AuthSession? build() {
    var active = true;
    ref.onDispose(() => active = false);
    unawaited(_restore(() => active));
    return null;
  }
  Future<void> _restore(bool Function() isActive) async {
    final access = await SecureStore.accessToken();
    final refresh = await SecureStore.refreshToken();
    if (access == null || refresh == null) return;
    try {
      final response = await ApiClient.instance.dio.get<Map<String,dynamic>>('/auth/me');
      final user = response.data!;
      if (isActive()) state = AuthSession(userId: user['id'] as String, name: user['name'] as String, email: user['email'] as String,
        nationality: user['nationality'] as String, preferredLanguage: user['preferredLanguage'] as String,
        accessToken: (await SecureStore.accessToken()) ?? access, refreshToken: (await SecureStore.refreshToken()) ?? refresh);
    } catch (_) { await SecureStore.clear(); }
  }
  Future<void> login(String email, String password) async => state = await ref.read(authRepositoryProvider).login(email,password);
  Future<void> signup({required String name, required String email, required String password,
    required String nationality, required String language, required bool consent, String? phone}) async {
    state = await ref.read(authRepositoryProvider).signup(name:name,email:email,password:password,nationality:nationality,language:language,consent:consent,phone:phone);
  }
  Future<void> logout() async { await ref.read(authRepositoryProvider).logout(); state = null; }
}
