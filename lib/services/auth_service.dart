import '../models/auth.dart';
import '../models/user.dart';
import 'api_client.dart';
import 'storage_service.dart';

class AuthService {
  final ApiClient _api;
  final StorageService _storage;

  AuthService(this._api, this._storage);

  Future<User> register({
    required String username,
    required String password,
    String? employeeCode,
  }) async {
    final body = <String, dynamic>{
      'username': username,
      'password': password,
      'employee_code': employeeCode,
    };
    final res = await _api.postJson('/auth/register', body, auth: false);
    return User.fromJson(res.json!['user'] ?? res.json!);
  }

  Future<AuthResponse> login({
    required String username,
    required String password,
  }) async {
    final res = await _api.postForm('/auth/login', {
      'username': username,
      'password': password,
    });
    final authResp = AuthResponse.fromJson(res.json!);
    await _storage.saveTokens(authResp.accessToken, authResp.refreshToken);
    await _storage.saveUser(authResp.user);
    return authResp;
  }

  Future<void> logout() => _storage.clear();

  Future<User?> currentUser() => _storage.getUser();

  Future<bool> hasSession() async {
    final t = await _storage.getAccessToken();
    return t != null;
  }
}
