import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/report_request.dart';
import '../models/report_response.dart';
import 'api_client.dart';

class ReportResult<T> {
  final T? data;
  final String? filePath;

  ReportResult({this.data, this.filePath});

  bool get isFile => filePath != null;
}

class ReportService {
  final ApiClient _api;

  ReportService(this._api);

  Future<ReportResult<EmployeePayrollReportData>> employeeReport(
    EmployeeReportRequest req,
  ) async {
    final expectBin = req.reportFormat != null;
    final res = await _api.postJson(
      '/reports/employee',
      req.toJson(),
      expectBinary: expectBin,
    );
    if (res.isFile) {
      final path = await _saveFile(res);
      return ReportResult(filePath: path);
    }
    return ReportResult(data: EmployeePayrollReportData.fromJson(res.json!));
  }

  Future<ReportResult<DepartmentPayrollReportData>> departmentReport(
    DepartmentReportRequest req,
  ) async {
    final expectBin = req.reportFormat != null;
    final res = await _api.postJson(
      '/reports/department',
      req.toJson(),
      expectBinary: expectBin,
    );
    if (res.isFile) {
      final path = await _saveFile(res);
      return ReportResult(filePath: path);
    }
    return ReportResult(data: DepartmentPayrollReportData.fromJson(res.json!));
  }

  Future<ReportResult<PayrollSummaryReportData>> summaryReport(
    SummaryReportRequest req,
  ) async {
    final expectBin = req.reportFormat != null;
    final res = await _api.postJson(
      '/reports/summary',
      req.toJson(),
      expectBinary: expectBin,
    );
    if (res.isFile) {
      final path = await _saveFile(res);
      return ReportResult(filePath: path);
    }
    return ReportResult(data: PayrollSummaryReportData.fromJson(res.json!));
  }

  Future<String> _saveFile(ApiResponse res) async {
    final dir = await getApplicationDocumentsDirectory();
    final fileName =
        _extractFilename(res.contentDisposition) ??
        'report_${DateTime.now().millisecondsSinceEpoch}';
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(res.bytes!);
    return file.path;
  }

  String? _extractFilename(String? cd) {
    if (cd == null) return null;
    final match = RegExp(r'filename="?([^";\s]+)"?').firstMatch(cd);
    return match?.group(1);
  }
}
