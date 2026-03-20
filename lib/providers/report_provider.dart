import 'package:flutter/material.dart';
import '../models/api_error.dart';
import '../models/report_request.dart';
import '../models/report_response.dart';
import '../services/report_service.dart';

class ReportProvider extends ChangeNotifier {
  final ReportService _service;

  ReportProvider(this._service);

  bool _loading = false;
  String? _error;

  EmployeePayrollReportData? _employeeData;
  DepartmentPayrollReportData? _departmentData;
  PayrollSummaryReportData? _summaryData;
  String? _lastFilePath;

  bool get loading => _loading;
  String? get error => _error;
  EmployeePayrollReportData? get employeeData => _employeeData;
  DepartmentPayrollReportData? get departmentData => _departmentData;
  PayrollSummaryReportData? get summaryData => _summaryData;
  String? get lastFilePath => _lastFilePath;

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<bool> fetchEmployeeReport(EmployeeReportRequest req) async {
    _loading = true;
    _error = null;
    _employeeData = null;
    _lastFilePath = null;
    notifyListeners();
    try {
      final result = await _service.employeeReport(req);
      if (result.isFile) {
        _lastFilePath = result.filePath;
      } else {
        _employeeData = result.data;
      }
      _loading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.error.message;
      _loading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Ошибка: $e';
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> fetchDepartmentReport(DepartmentReportRequest req) async {
    _loading = true;
    _error = null;
    _departmentData = null;
    _lastFilePath = null;
    notifyListeners();
    try {
      final result = await _service.departmentReport(req);
      if (result.isFile) {
        _lastFilePath = result.filePath;
      } else {
        _departmentData = result.data;
      }
      _loading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.error.message;
      _loading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Ошибка: $e';
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> fetchSummaryReport(SummaryReportRequest req) async {
    _loading = true;
    _error = null;
    _summaryData = null;
    _lastFilePath = null;
    notifyListeners();
    try {
      final result = await _service.summaryReport(req);
      if (result.isFile) {
        _lastFilePath = result.filePath;
      } else {
        _summaryData = result.data;
      }
      _loading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.error.message;
      _loading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Ошибка: $e';
      _loading = false;
      notifyListeners();
      return false;
    }
  }
}
