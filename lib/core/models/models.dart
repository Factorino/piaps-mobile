// ── Enums ──

enum UserRole {
  employee(0, 'Сотрудник'),
  accountant(1, 'Бухгалтер'),
  administrator(2, 'Администратор');

  const UserRole(this.value, this.label);
  final int value;
  final String label;

  static UserRole fromValue(int v) =>
      UserRole.values.firstWhere((e) => e.value == v);
}

enum PayrollItemType {
  accrual('accrual', 'Начисление'),
  deduction('deduction', 'Удержание');

  const PayrollItemType(this.value, this.label);
  final String value;
  final String label;

  static PayrollItemType fromValue(String v) =>
      PayrollItemType.values.firstWhere((e) => e.value == v);
}

enum PayrollStatus {
  draft('draft', 'Черновик'),
  confirmed('confirmed', 'Подтверждён'),
  cancelled('cancelled', 'Отменён');

  const PayrollStatus(this.value, this.label);
  final String value;
  final String label;

  static PayrollStatus fromValue(String v) =>
      PayrollStatus.values.firstWhere((e) => e.value == v);
}

enum ReportFormat {
  pdf('pdf'),
  excel('excel');

  const ReportFormat(this.value);
  final String value;
}

// ── Helper: Python Decimal приходит как String, num или null ──

double _toDouble(dynamic v) {
  if (v == null) return 0.0;
  if (v is num) return v.toDouble();
  if (v is String) return double.parse(v);
  return 0.0;
}

// ── Views ──

class UserView {
  final String id;
  final String username;
  final UserRole role;
  final String? employeeId;

  const UserView({
    required this.id,
    required this.username,
    required this.role,
    this.employeeId,
  });

  factory UserView.fromJson(Map<String, dynamic> json) => UserView(
        id: json['id'] as String,
        username: json['username'] as String,
        role: UserRole.fromValue(json['role'] as int),
        employeeId: json['employee_id'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'role': role.value,
        'employee_id': employeeId,
      };

  bool get isEmployee => role == UserRole.employee;
  bool get isAccountant => role == UserRole.accountant;
  bool get isAdmin => role == UserRole.administrator;
  bool get isAtLeastAccountant => role.value >= UserRole.accountant.value;
}

class EmployeeView {
  final String id;
  final String code;
  final String lastName;
  final String firstName;
  final String? middleName;
  final String hireDate;
  final String departmentId;
  final String positionId;

  const EmployeeView({
    required this.id,
    required this.code,
    required this.lastName,
    required this.firstName,
    this.middleName,
    required this.hireDate,
    required this.departmentId,
    required this.positionId,
  });

  factory EmployeeView.fromJson(Map<String, dynamic> json) => EmployeeView(
        id: json['id'] as String,
        code: json['code'] as String,
        lastName: json['last_name'] as String,
        firstName: json['first_name'] as String,
        middleName: json['middle_name'] as String?,
        hireDate: json['hire_date'] as String,
        departmentId: json['department_id'] as String,
        positionId: json['position_id'] as String,
      );

  String get fullName =>
      [lastName, firstName, middleName].where((s) => s != null && s.isNotEmpty).join(' ');
}

class DepartmentView {
  final String id;
  final String code;
  final String name;
  final String? description;

  const DepartmentView({
    required this.id,
    required this.code,
    required this.name,
    this.description,
  });

  factory DepartmentView.fromJson(Map<String, dynamic> json) =>
      DepartmentView(
        id: json['id'] as String,
        code: json['code'] as String,
        name: json['name'] as String,
        description: json['description'] as String?,
      );
}

// ── Auth ──

class LoginResponse {
  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final UserView user;

  const LoginResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.user,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
        accessToken: json['access_token'] as String,
        refreshToken: json['refresh_token'] as String,
        tokenType: json['token_type'] as String,
        user: UserView.fromJson(json['user'] as Map<String, dynamic>),
      );
}

// ── Pagination ──

class PaginationResult<T> {
  final List<T> data;
  final int total;

  const PaginationResult({required this.data, required this.total});
}

// ── Reports ──

class EmployeePayrollReportData {
  final String employeeCode;
  final String employeeFullName;
  final String departmentName;
  final String positionName;
  final double baseSalary;
  final List<PayrollSheetReportData> sheets;
  final double totalAccruals;
  final double totalDeductions;
  final double totalNetSalary;

  const EmployeePayrollReportData({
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
        sheets: (json['sheets'] as List)
            .map((e) =>
                PayrollSheetReportData.fromJson(e as Map<String, dynamic>))
            .toList(),
        totalAccruals: _toDouble(json['total_accruals']),
        totalDeductions: _toDouble(json['total_deductions']),
        totalNetSalary: _toDouble(json['total_net_salary']),
      );
}

class PayrollSheetReportData {
  final String period;
  final double accrualsSum;
  final double deductionsSum;
  final double netSalary;
  final List<PayrollRecordReportData> records;

  const PayrollSheetReportData({
    required this.period,
    required this.accrualsSum,
    required this.deductionsSum,
    required this.netSalary,
    required this.records,
  });

  factory PayrollSheetReportData.fromJson(Map<String, dynamic> json) =>
      PayrollSheetReportData(
        period: json['period'] as String,
        accrualsSum: _toDouble(json['accruals_sum']),
        deductionsSum: _toDouble(json['deductions_sum']),
        netSalary: _toDouble(json['net_salary']),
        records: (json['records'] as List)
            .map((e) =>
                PayrollRecordReportData.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class PayrollRecordReportData {
  final String payrollItemCode;
  final String payrollItemName;
  final PayrollItemType payrollType;
  final double amount;
  final String? comment;

  const PayrollRecordReportData({
    required this.payrollItemCode,
    required this.payrollItemName,
    required this.payrollType,
    required this.amount,
    this.comment,
  });

  factory PayrollRecordReportData.fromJson(Map<String, dynamic> json) =>
      PayrollRecordReportData(
        payrollItemCode: json['payroll_item_code'] as String,
        payrollItemName: json['payroll_item_name'] as String,
        payrollType: PayrollItemType.fromValue(json['payroll_type'] as String),
        amount: _toDouble(json['amount']),
        comment: json['comment'] as String?,
      );
}

class DepartmentPayrollReportData {
  final String departmentCode;
  final String departmentName;
  final String? periodFrom;
  final String? periodTo;
  final List<EmployeePayrollSummary> employees;
  final double totalBaseSalary;
  final double totalAccruals;
  final double totalDeductions;
  final double totalNetSalary;
  final int employeeCount;

  const DepartmentPayrollReportData({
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
        periodFrom: json['period_from'] as String?,
        periodTo: json['period_to'] as String?,
        employees: (json['employees'] as List)
            .map((e) =>
                EmployeePayrollSummary.fromJson(e as Map<String, dynamic>))
            .toList(),
        totalBaseSalary: _toDouble(json['total_base_salary']),
        totalAccruals: _toDouble(json['total_accruals']),
        totalDeductions: _toDouble(json['total_deductions']),
        totalNetSalary: _toDouble(json['total_net_salary']),
        employeeCount: json['employee_count'] as int,
      );
}

class EmployeePayrollSummary {
  final String employeeCode;
  final String employeeFullName;
  final String positionName;
  final double baseSalary;
  final double accrualsSum;
  final double deductionsSum;
  final double netSalary;

  const EmployeePayrollSummary({
    required this.employeeCode,
    required this.employeeFullName,
    required this.positionName,
    required this.baseSalary,
    required this.accrualsSum,
    required this.deductionsSum,
    required this.netSalary,
  });

  factory EmployeePayrollSummary.fromJson(Map<String, dynamic> json) =>
      EmployeePayrollSummary(
        employeeCode: json['employee_code'] as String,
        employeeFullName: json['employee_full_name'] as String,
        positionName: json['position_name'] as String,
        baseSalary: _toDouble(json['base_salary']),
        accrualsSum: _toDouble(json['accruals_sum']),
        deductionsSum: _toDouble(json['deductions_sum']),
        netSalary: _toDouble(json['net_salary']),
      );
}

class PayrollSummaryReportData {
  final String? periodFrom;
  final String? periodTo;
  final List<DepartmentPayrollSummary> departments;
  final int totalEmployeeCount;
  final double grandTotalBaseSalary;
  final double grandTotalAccruals;
  final double grandTotalDeductions;
  final double grandTotalNetSalary;

  const PayrollSummaryReportData({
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
        periodFrom: json['period_from'] as String?,
        periodTo: json['period_to'] as String?,
        departments: (json['departments'] as List)
            .map((e) =>
                DepartmentPayrollSummary.fromJson(e as Map<String, dynamic>))
            .toList(),
        totalEmployeeCount: json['total_employee_count'] as int,
        grandTotalBaseSalary:
            _toDouble(json['grand_total_base_salary']),
        grandTotalAccruals: _toDouble(json['grand_total_accruals']),
        grandTotalDeductions:
            _toDouble(json['grand_total_deductions']),
        grandTotalNetSalary:
            _toDouble(json['grand_total_net_salary']),
      );
}

class DepartmentPayrollSummary {
  final String departmentCode;
  final String departmentName;
  final int employeeCount;
  final double totalBaseSalary;
  final double totalAccruals;
  final double totalDeductions;
  final double totalNetSalary;

  const DepartmentPayrollSummary({
    required this.departmentCode,
    required this.departmentName,
    required this.employeeCount,
    required this.totalBaseSalary,
    required this.totalAccruals,
    required this.totalDeductions,
    required this.totalNetSalary,
  });

  factory DepartmentPayrollSummary.fromJson(Map<String, dynamic> json) =>
      DepartmentPayrollSummary(
        departmentCode: json['department_code'] as String,
        departmentName: json['department_name'] as String,
        employeeCount: json['employee_count'] as int,
        totalBaseSalary: _toDouble(json['total_base_salary']),
        totalAccruals: _toDouble(json['total_accruals']),
        totalDeductions: _toDouble(json['total_deductions']),
        totalNetSalary: _toDouble(json['total_net_salary']),
      );
}
