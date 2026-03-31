import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/models/models.dart';

// ── Employees list provider ──
final employeesProvider = FutureProvider<List<EmployeeView>>((ref) async {
  return ApiClient.instance.searchEmployees();
});

// ── Departments list provider ──
final departmentsProvider = FutureProvider<List<DepartmentView>>((ref) async {
  return ApiClient.instance.searchDepartments();
});

// ── Report state ──

enum ReportType { summary, department, employee }

class ReportParams {
  final ReportType type;
  final String? employeeId;
  final String? departmentId;
  final String? dateFrom;
  final String? dateTo;
  final PayrollStatus? status;

  const ReportParams({
    this.type = ReportType.summary,
    this.employeeId,
    this.departmentId,
    this.dateFrom,
    this.dateTo,
    this.status,
  });

  ReportParams copyWith({
    ReportType? type,
    String? employeeId,
    String? departmentId,
    String? dateFrom,
    String? dateTo,
    PayrollStatus? status,
    bool clearEmployeeId = false,
    bool clearDepartmentId = false,
    bool clearDateFrom = false,
    bool clearDateTo = false,
    bool clearStatus = false,
  }) =>
      ReportParams(
        type: type ?? this.type,
        employeeId:
            clearEmployeeId ? null : (employeeId ?? this.employeeId),
        departmentId:
            clearDepartmentId ? null : (departmentId ?? this.departmentId),
        dateFrom: clearDateFrom ? null : (dateFrom ?? this.dateFrom),
        dateTo: clearDateTo ? null : (dateTo ?? this.dateTo),
        status: clearStatus ? null : (status ?? this.status),
      );

  bool get canSubmit {
    switch (type) {
      case ReportType.summary:
        return true;
      case ReportType.employee:
        return employeeId != null && employeeId!.isNotEmpty;
      case ReportType.department:
        return departmentId != null && departmentId!.isNotEmpty;
    }
  }
}

class ReportResult {
  final dynamic data; // One of the three report types
  final bool isLoading;
  final String? error;

  const ReportResult({this.data, this.isLoading = false, this.error});
}

class ReportNotifier extends StateNotifier<ReportResult> {
  ReportNotifier() : super(const ReportResult());

  final _api = ApiClient.instance;

  Future<void> fetchReport(ReportParams params) async {
    state = const ReportResult(isLoading: true);
    try {
      dynamic data;
      switch (params.type) {
        case ReportType.employee:
          data = await _api.employeeReport(
            employeeId: params.employeeId!,
            dateFrom: params.dateFrom,
            dateTo: params.dateTo,
            status: params.status,
          );
        case ReportType.department:
          data = await _api.departmentReport(
            departmentId: params.departmentId!,
            dateFrom: params.dateFrom,
            dateTo: params.dateTo,
            status: params.status,
          );
        case ReportType.summary:
          data = await _api.summaryReport(
            dateFrom: params.dateFrom,
            dateTo: params.dateTo,
            status: params.status,
          );
      }
      state = ReportResult(data: data);
    } catch (e) {
      state = ReportResult(error: 'Ошибка получения отчёта');
    }
  }

  Future<File?> downloadReport(ReportParams params, ReportFormat format) async {
    try {
      return await _api.downloadReport(
        reportType: params.type.name,
        format: format,
        employeeId: params.employeeId,
        departmentId: params.departmentId,
        dateFrom: params.dateFrom,
        dateTo: params.dateTo,
        status: params.status,
      );
    } catch (_) {
      return null;
    }
  }

  void clear() {
    state = const ReportResult();
  }
}

final reportParamsProvider = StateProvider<ReportParams>(
  (ref) => const ReportParams(),
);

final reportResultProvider =
    StateNotifierProvider<ReportNotifier, ReportResult>(
  (ref) => ReportNotifier(),
);
