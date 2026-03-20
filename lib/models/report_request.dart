class DateBetween {
  final String? valueFrom;
  final String? valueTo;

  DateBetween({this.valueFrom, this.valueTo});

  Map<String, dynamic> toJson() => {
    'value_from': valueFrom,
    'value_to': valueTo,
  };
}

enum PayrollStatus { draft, confirmed, cancelled }

extension PayrollStatusExt on PayrollStatus {
  String get value {
    switch (this) {
      case PayrollStatus.draft:
        return 'draft';
      case PayrollStatus.confirmed:
        return 'confirmed';
      case PayrollStatus.cancelled:
        return 'cancelled';
    }
  }

  String get label {
    switch (this) {
      case PayrollStatus.draft:
        return 'Черновик';
      case PayrollStatus.confirmed:
        return 'Подтверждён';
      case PayrollStatus.cancelled:
        return 'Отменён';
    }
  }
}

enum ReportFormat { pdf, excel }

extension ReportFormatExt on ReportFormat {
  String get value {
    switch (this) {
      case ReportFormat.pdf:
        return 'pdf';
      case ReportFormat.excel:
        return 'excel';
    }
  }
}

class EmployeeReportRequest {
  final String employeeId;
  final DateBetween period;
  final PayrollStatus? status;
  final ReportFormat? reportFormat;

  EmployeeReportRequest({
    required this.employeeId,
    required this.period,
    this.status,
    this.reportFormat,
  });

  Map<String, dynamic> toJson() => {
    'employee_id': employeeId,
    'period': period.toJson(),
    'status': status?.value,
    'report_format': reportFormat?.value,
  };
}

class DepartmentReportRequest {
  final String departmentId;
  final DateBetween period;
  final PayrollStatus? status;
  final ReportFormat? reportFormat;

  DepartmentReportRequest({
    required this.departmentId,
    required this.period,
    this.status,
    this.reportFormat,
  });

  Map<String, dynamic> toJson() => {
    'department_id': departmentId,
    'period': period.toJson(),
    'status': status?.value,
    'report_format': reportFormat?.value,
  };
}

class SummaryReportRequest {
  final DateBetween period;
  final PayrollStatus? status;
  final ReportFormat? reportFormat;

  SummaryReportRequest({required this.period, this.status, this.reportFormat});

  Map<String, dynamic> toJson() => {
    'period': period.toJson(),
    'status': status?.value,
    'report_format': reportFormat?.value,
  };
}
