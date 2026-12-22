import '../models/user.dart';
import 'api_client.dart';

class AuthResult {
  final String token;
  final AppUser user;
  const AuthResult(this.token, this.user);
}

class AuthService {
  AuthService(this.api);
  final ApiClient api;

  Future<AuthResult> login(String email, String password) async {
    final data = await api.post('/auth/login', body: {
      'email': email,
      'password': password,
    }) as Map<String, dynamic>;
    return AuthResult(
      data['access_token'] as String,
      AppUser.fromJson(data['user'] as Map<String, dynamic>),
    );
  }

  Future<AppUser> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final data = await api.post('/auth/register', body: {
      'name': name,
      'email': email,
      'phone_number': phone,
      'password': password,
    }) as Map<String, dynamic>;
    return AppUser.fromJson(data);
  }

  Future<AppUser> me() async =>
      AppUser.fromJson(await api.get('/auth/me') as Map<String, dynamic>);

  /// Used by Settings -> "Save & test connection".
  Future<void> health() async {
    await api.get('/health');
  }
}
