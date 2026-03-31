import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';

import '../models/models.dart';

const _kAccessTokenKey = 'access_token';
const _kRefreshTokenKey = 'refresh_token';
const _kUserKey = 'user_json';

class ApiClient {
  ApiClient._();
  static final instance = ApiClient._();

  static const baseUrl = 'http://192.168.1.100:8000';

  final _storage = const FlutterSecureStorage();

  late final Dio dio = _createDio();

  String? _accessToken;
  String? _refreshToken;
  UserView? _currentUser;
  bool _isRefreshing = false;

  UserView? get currentUser => _currentUser;

  // ── Init ──

  Dio _createDio() {
    final d = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Content-Type': 'application/json'},
    ));

    d.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        if (_accessToken != null) {
          options.headers['Authorization'] = 'Bearer $_accessToken';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401 && !_isRefreshing) {
          try {
            await _refreshTokens();
            final opts = error.requestOptions;
            opts.headers['Authorization'] = 'Bearer $_accessToken';
            final response = await dio.fetch(opts);
            return handler.resolve(response);
          } catch (_) {
            await clearTokens();
            return handler.next(error);
          }
        }
        handler.next(error);
      },
    ));

    return d;
  }

  // ── Token persistence ──

  Future<void> loadTokens() async {
    _accessToken = await _storage.read(key: _kAccessTokenKey);
    _refreshToken = await _storage.read(key: _kRefreshTokenKey);
    final userJson = await _storage.read(key: _kUserKey);
    if (userJson != null) {
      try {
        _currentUser = UserView.fromJson(
          _parseJson(userJson),
        );
      } catch (_) {
        _currentUser = null;
      }
    }
  }

  Future<void> saveTokens(LoginResponse response) async {
    _accessToken = response.accessToken;
    _refreshToken = response.refreshToken;
    _currentUser = response.user;
    await _storage.write(key: _kAccessTokenKey, value: _accessToken);
    await _storage.write(key: _kRefreshTokenKey, value: _refreshToken);
    await _storage.write(
      key: _kUserKey,
      value: _toJson(_currentUser!.toJson()),
    );
  }

  Future<void> clearTokens() async {
    _accessToken = null;
    _refreshToken = null;
    _currentUser = null;
    await _storage.deleteAll();
  }

  bool get hasTokens => _accessToken != null;

  Future<void> _refreshTokens() async {
    if (_refreshToken == null) throw Exception('No refresh token');
    _isRefreshing = true;
    try {
      final resp = await Dio(BaseOptions(baseUrl: baseUrl)).post(
        '/auth/refresh',
        data: {'refresh_token': _refreshToken},
      );
      final loginResp = LoginResponse.fromJson(resp.data as Map<String, dynamic>);
      await saveTokens(loginResp);
    } finally {
      _isRefreshing = false;
    }
  }

  // ── Auth API ──

  Future<LoginResponse> login(String username, String password) async {
    final resp = await dio.post(
      '/auth/login',
      data: 'username=${Uri.encodeComponent(username)}&password=${Uri.encodeComponent(password)}',
      options: Options(
        contentType: 'application/x-www-form-urlencoded',
      ),
    );
    return LoginResponse.fromJson(resp.data as Map<String, dynamic>);
  }

  Future<void> register({
    required String username,
    required String password,
    String? employeeCode,
  }) async {
    await dio.post('/auth/register', data: {
      'username': username,
      'password': password,
      if (employeeCode != null && employeeCode.isNotEmpty)
        'employee_code': employeeCode,
    });
  }

  // ── Users API ──

  Future<UserView> getCurrentUser() async {
    final resp = await dio.get('/users/me');
    final user = UserView.fromJson(resp.data['user'] as Map<String, dynamic>);
    _currentUser = user;
    return user;
  }

  // ── Employees API ──

  Future<List<EmployeeView>> searchEmployees({int pageSize = 100}) async {
    final resp = await dio.post('/employees/search', data: {
      'pagination': {'page': 1, 'page_size': pageSize},
    });
    final result = resp.data['result'] as Map<String, dynamic>;
    return (result['data'] as List)
        .map((e) => EmployeeView.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ── Departments API ──

  Future<List<DepartmentView>> searchDepartments({int pageSize = 100}) async {
    final resp = await dio.post('/departments/search', data: {
      'pagination': {'page': 1, 'page_size': pageSize},
    });
    final result = resp.data['result'] as Map<String, dynamic>;
    return (result['data'] as List)
        .map((e) => DepartmentView.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ── Reports API (JSON for UI) ──

  Future<EmployeePayrollReportData> employeeReport({
    required String employeeId,
    String? dateFrom,
    String? dateTo,
    PayrollStatus? status,
  }) async {
    final resp = await dio.post('/reports/employee', data: {
      'employee_id': employeeId,
      'period': {
        'value_from': dateFrom,
        'value_to': dateTo,
      },
      if (status != null) 'status': status.value,
    });
    return EmployeePayrollReportData.fromJson(resp.data as Map<String, dynamic>);
  }

  Future<DepartmentPayrollReportData> departmentReport({
    required String departmentId,
    String? dateFrom,
    String? dateTo,
    PayrollStatus? status,
  }) async {
    final resp = await dio.post('/reports/department', data: {
      'department_id': departmentId,
      'period': {
        'value_from': dateFrom,
        'value_to': dateTo,
      },
      if (status != null) 'status': status.value,
    });
    return DepartmentPayrollReportData.fromJson(
        resp.data as Map<String, dynamic>);
  }

  Future<PayrollSummaryReportData> summaryReport({
    String? dateFrom,
    String? dateTo,
    PayrollStatus? status,
  }) async {
    final resp = await dio.post('/reports/summary', data: {
      'period': {
        'value_from': dateFrom,
        'value_to': dateTo,
      },
      if (status != null) 'status': status.value,
    });
    return PayrollSummaryReportData.fromJson(
        resp.data as Map<String, dynamic>);
  }

  // ── Reports API (File download) ──

  Future<File> downloadReport({
    required String reportType,
    required ReportFormat format,
    String? employeeId,
    String? departmentId,
    String? dateFrom,
    String? dateTo,
    PayrollStatus? status,
  }) async {
    final String endpoint;
    final Map<String, dynamic> body;

    switch (reportType) {
      case 'employee':
        endpoint = '/reports/employee';
        body = {
          'employee_id': employeeId,
          'period': {'value_from': dateFrom, 'value_to': dateTo},
          'report_format': format.value,
          if (status != null) 'status': status.value,
        };
      case 'department':
        endpoint = '/reports/department';
        body = {
          'department_id': departmentId,
          'period': {'value_from': dateFrom, 'value_to': dateTo},
          'report_format': format.value,
          if (status != null) 'status': status.value,
        };
      default:
        endpoint = '/reports/summary';
        body = {
          'period': {'value_from': dateFrom, 'value_to': dateTo},
          'report_format': format.value,
          if (status != null) 'status': status.value,
        };
    }

    final resp = await dio.post(
      endpoint,
      data: body,
      options: Options(responseType: ResponseType.bytes),
    );

    // Определяем имя файла
    final disposition = resp.headers.value('content-disposition') ?? '';
    final match = RegExp(r'filename="?([^"]+)"?').firstMatch(disposition);
    final ext = format == ReportFormat.pdf ? 'pdf' : 'xlsx';
    final filename = match?.group(1) ?? '${reportType}_report.$ext';

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$filename');
    await file.writeAsBytes(resp.data as List<int>);
    return file;
  }

  // ── JSON helpers ──

  Map<String, dynamic> _parseJson(String jsonStr) {
    return jsonDecode(jsonStr) as Map<String, dynamic>;
  }

  String _toJson(Map<String, dynamic> map) {
    return jsonEncode(map);
  }
}
