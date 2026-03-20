import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/api_error.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;

  AuthProvider(this._authService);

  User? _user;
  bool _loading = false;
  String? _error;

  User? get user => _user;
  bool get loading => _loading;
  String? get error => _error;
  bool get isLoggedIn => _user != null;

  Future<void> tryRestoreSession() async {
    final hasSession = await _authService.hasSession();
    if (hasSession) {
      _user = await _authService.currentUser();
      notifyListeners();
    }
  }

  Future<bool> register({
    required String username,
    required String password,
    String? employeeCode,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await _authService.register(
        username: username,
        password: password,
        employeeCode: employeeCode,
      );
      _loading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.error.message;
      _loading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Ошибка подключения: $e';
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login({
    required String username,
    required String password,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final resp = await _authService.login(
        username: username,
        password: password,
      );
      _user = resp.user;
      _loading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.error.message;
      _loading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Ошибка подключения: $e';
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    notifyListeners();
  }
}
