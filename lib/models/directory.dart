class EmployeeView {
  final String id;
  final String lastName;
  final String firstName;
  final String? middleName;

  EmployeeView({
    required this.id,
    required this.lastName,
    required this.firstName,
    this.middleName,
  });

  factory EmployeeView.fromJson(Map<String, dynamic> json) {
    return EmployeeView(
      id: json['id'] as String,
      lastName: json['last_name'] as String,
      firstName: json['first_name'] as String,
      middleName: json['middle_name'] as String?,
    );
  }

  String get fullName {
    final parts = [lastName, firstName];
    if (middleName != null && middleName!.isNotEmpty) {
      parts.add(middleName!);
    }
    return parts.join(' ');
  }
}

class DepartmentView {
  final String id;
  final String name;

  DepartmentView({
    required this.id,
    required this.name,
  });

  factory DepartmentView.fromJson(Map<String, dynamic> json) {
    return DepartmentView(
      id: json['id'] as String,
      name: json['name'] as String,
    );
  }
}
