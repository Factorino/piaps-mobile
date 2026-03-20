import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../models/api_error.dart';
import '../utils/constants.dart';
import 'storage_service.dart';

class ApiResponse {
  final int statusCode;
  final Map<String, dynamic>? json;
  final Uint8List? bytes;
  final String? contentDisposition;
  final String? contentType;

  ApiResponse({
    required this.statusCode,
    this.json,
    this.bytes,
    this.contentDisposition,
    this.contentType,
  });

  bool get isFile =>
      contentType != null && !contentType!.contains('application/json');
}

typedef LogoutCallback = Future<void> Function();

class ApiClient {
  final StorageService _storage;
  LogoutCallback? onForceLogout;

  ApiClient(this._storage);

  Future<ApiResponse> postJson(
    String path,
    Map<String, dynamic> body, {
    bool auth = true,
    bool expectBinary = false,
  }) async {
    return _executeWithRefresh(() async {
      final headers = <String, String>{'Content-Type': 'application/json'};
      if (auth) {
        final token = await _storage.getAccessToken();
        if (token != null) headers['Authorization'] = 'Bearer $token';
      }
      final uri = Uri.parse('${AppConstants.baseUrl}$path');
      final response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode(body),
      );
      return _parse(response, expectBinary: expectBinary);
    });
  }

  Future<ApiResponse> postForm(String path, Map<String, String> fields) async {
    final uri = Uri.parse('${AppConstants.baseUrl}$path');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: fields,
    );
    return _parse(response);
  }

  ApiResponse _parse(http.Response res, {bool expectBinary = false}) {
    if (res.statusCode >= 200 && res.statusCode < 300) {
      final ct = res.headers['content-type'] ?? '';
      if (expectBinary && !ct.contains('application/json')) {
        return ApiResponse(
          statusCode: res.statusCode,
          bytes: res.bodyBytes,
          contentDisposition: res.headers['content-disposition'],
          contentType: ct,
        );
      }
      return ApiResponse(
        statusCode: res.statusCode,
        json: jsonDecode(res.body) as Map<String, dynamic>,
      );
    }
    // Error
    Map<String, dynamic>? errJson;
    try {
      errJson = jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {}
    final apiErr = errJson != null
        ? ApiError.fromJson(errJson, res.statusCode)
        : ApiError(
            statusCode: res.statusCode,
            errorType: 'http_error',
            message: 'HTTP ${res.statusCode}',
          );
    throw ApiException(apiErr);
  }

  Future<ApiResponse> _executeWithRefresh(
    Future<ApiResponse> Function() action,
  ) async {
    try {
      return await action();
    } on ApiException catch (e) {
      if (e.error.statusCode != 401) rethrow;
    }
    // Попытка refresh
    final refreshed = await _tryRefresh();
    if (!refreshed) {
      if (onForceLogout != null) await onForceLogout!();
      throw ApiException(
        ApiError(
          statusCode: 401,
          errorType: 'auth_error',
          message: 'Сессия истекла. Войдите заново.',
        ),
      );
    }
    // Повтор оригинального запроса
    try {
      return await action();
    } on ApiException catch (e) {
      if (e.error.statusCode == 401 && onForceLogout != null) {
        await onForceLogout!();
      }
      rethrow;
    }
  }

  Future<bool> _tryRefresh() async {
    final refreshToken = await _storage.getRefreshToken();
    if (refreshToken == null) return false;
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}/auth/refresh');
      final res = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refresh_token': refreshToken}),
      );
      if (res.statusCode != 200) return false;
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      await _storage.saveTokens(data['access_token'], data['refresh_token']);
      return true;
    } catch (_) {
      return false;
    }
  }
}
