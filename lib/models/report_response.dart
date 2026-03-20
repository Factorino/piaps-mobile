// Employee Report

class PayrollRecord {
  final String payrollItemCode;
  final String payrollItemName;
  final String payrollType; // accrual | deduction
  final double amount;
  final String? comment;

  PayrollRecord({
    required this.payrollItemCode,
    required this.payrollItemName,
    required this.payrollType,
    required this.amount,
    this.comment,
  });

  factory PayrollRecord.fromJson(Map<String, dynamic> json) => PayrollRecord(
    payrollItemCode: json['payroll_item_code'] as String,
    payrollItemName: json['payroll_item_name'] as String,
    payrollType: json['payroll_type'] as String,
    amount: _toDouble(json['amount']),
    comment: json['comment'],
  );
}

class PayrollSheet {
  final String period;
  final double accrualsSum;
  final double deductionsSum;
  final double netSalary;
  final List<PayrollRecord> records;

  PayrollSheet({
    required this.period,
    required this.accrualsSum,
    required this.deductionsSum,
    required this.netSalary,
    required this.records,
  });

  factory PayrollSheet.fromJson(Map<String, dynamic> json) => PayrollSheet(
    period: json['period'] as String,
    accrualsSum: _toDouble(json['accruals_sum']),
    deductionsSum: _toDouble(json['deductions_sum']),
    netSalary: _toDouble(json['net_salary']),
    records: (json['records'] as List? ?? [])
        .map((r) => PayrollRecord.fromJson(r))
        .toList(),
  );
}

class EmployeePayrollReportData {
  final String employeeCode;
  final String employeeFullName;
  final String departmentName;
  final String positionName;
  final double baseSalary;
  final List<PayrollSheet> sheets;
  final double totalAccruals;
  final double totalDeductions;
  final double totalNetSalary;

  EmployeePayrollReportData({
    required this.employeeCode,
    required this.employeeFullName,
    required this.departmentName,
    required this.positionName,
    required this.baseSalary,
    required this.sheets,
    required this.totalAccruals,
    required this.totalDeductions,
    required this.totalNetSalary,
  });

  factory EmployeePayrollReportData.fromJson(Map<String, dynamic> json) =>
      EmployeePayrollReportData(
        employeeCode: json['employee_code'] as String,
        employeeFullName: json['employee_full_name'] as String,
        departmentName: json['department_name'] as String,
        positionName: json['position_name'] as String,
        baseSalary: _toDouble(json['base_salary']),
        sheets: (json['sheets'] as List? ?? [])
            .map((s) => PayrollSheet.fromJson(s))
            .toList(),
        totalAccruals: _toDouble(json['total_accruals']),
        totalDeductions: _toDouble(json['total_deductions']),
        totalNetSalary: _toDouble(json['total_net_salary']),
      );
}

// Department Report

class DepartmentEmployee {
  final String employeeCode;
  final String employeeFullName;
  final String positionName;
  final double baseSalary;
  final double accrualsSum;
  final double deductionsSum;
  final double netSalary;

  DepartmentEmployee({
    required this.employeeCode,
    required this.employeeFullName,
    required this.positionName,
    required this.baseSalary,
    required this.accrualsSum,
    required this.deductionsSum,
    required this.netSalary,
  });

  factory DepartmentEmployee.fromJson(Map<String, dynamic> json) =>
      DepartmentEmployee(
        employeeCode: json['employee_code'] as String,
        employeeFullName: json['employee_full_name'] as String,
        positionName: json['position_name'] as String,
        baseSalary: _toDouble(json['base_salary']),
        accrualsSum: _toDouble(json['accruals_sum']),
        deductionsSum: _toDouble(json['deductions_sum']),
        netSalary: _toDouble(json['net_salary']),
      );
}

class DepartmentPayrollReportData {
  final String departmentCode;
  final String departmentName;
  final String? periodFrom;
  final String? periodTo;
  final List<DepartmentEmployee> employees;
  final double totalBaseSalary;
  final double totalAccruals;
  final double totalDeductions;
  final double totalNetSalary;
  final int employeeCount;

  DepartmentPayrollReportData({
    required this.departmentCode,
    required this.departmentName,
    this.periodFrom,
    this.periodTo,
    required this.employees,
    required this.totalBaseSalary,
    required this.totalAccruals,
    required this.totalDeductions,
    required this.totalNetSalary,
    required this.employeeCount,
  });

  factory DepartmentPayrollReportData.fromJson(Map<String, dynamic> json) =>
      DepartmentPayrollReportData(
        departmentCode: json['department_code'] as String,
        departmentName: json['department_name'] as String,
        periodFrom: json['period_from'],
        periodTo: json['period_to'],
        employees: (json['employees'] as List? ?? [])
            .map((e) => DepartmentEmployee.fromJson(e))
            .toList(),
        totalBaseSalary: _toDouble(json['total_base_salary']),
        totalAccruals: _toDouble(json['total_accruals']),
        totalDeductions: _toDouble(json['total_deductions']),
        totalNetSalary: _toDouble(json['total_net_salary']),
        employeeCount: json['employee_count'] ?? 0,
      );
}

// Summary Report

class SummaryDepartment {
  final String departmentCode;
  final String departmentName;
  final int employeeCount;
  final double totalBaseSalary;
  final double totalAccruals;
  final double totalDeductions;
  final double totalNetSalary;

  SummaryDepartment({
    required this.departmentCode,
    required this.departmentName,
    required this.employeeCount,
    required this.totalBaseSalary,
    required this.totalAccruals,
    required this.totalDeductions,
    required this.totalNetSalary,
  });

  factory SummaryDepartment.fromJson(Map<String, dynamic> json) =>
      SummaryDepartment(
        departmentCode: json['department_code'] as String,
        departmentName: json['department_name'] as String,
        employeeCount: json['employee_count'] ?? 0,
        totalBaseSalary: _toDouble(json['total_base_salary']),
        totalAccruals: _toDouble(json['total_accruals']),
        totalDeductions: _toDouble(json['total_deductions']),
        totalNetSalary: _toDouble(json['total_net_salary']),
      );
}

class PayrollSummaryReportData {
  final String? periodFrom;
  final String? periodTo;
  final List<SummaryDepartment> departments;
  final int totalEmployeeCount;
  final double grandTotalBaseSalary;
  final double grandTotalAccruals;
  final double grandTotalDeductions;
  final double grandTotalNetSalary;

  PayrollSummaryReportData({
    this.periodFrom,
    this.periodTo,
    required this.departments,
    required this.totalEmployeeCount,
    required this.grandTotalBaseSalary,
    required this.grandTotalAccruals,
    required this.grandTotalDeductions,
    required this.grandTotalNetSalary,
  });

  factory PayrollSummaryReportData.fromJson(Map<String, dynamic> json) =>
      PayrollSummaryReportData(
        periodFrom: json['period_from'],
        periodTo: json['period_to'],
        departments: (json['departments'] as List? ?? [])
            .map((d) => SummaryDepartment.fromJson(d))
            .toList(),
        totalEmployeeCount: json['total_employee_count'] ?? 0,
        grandTotalBaseSalary: _toDouble(json['grand_total_base_salary']),
        grandTotalAccruals: _toDouble(json['grand_total_accruals']),
        grandTotalDeductions: _toDouble(json['grand_total_deductions']),
        grandTotalNetSalary: _toDouble(json['grand_total_net_salary']),
      );
}

double _toDouble(dynamic v) {
  if (v == null) return 0.0;
  if (v is double) return v;
  if (v is int) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? 0.0;
  return 0.0;
}
