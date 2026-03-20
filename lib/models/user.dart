import 'dart:convert';

class User {
  final String id;
  final String username;
  final int role;
  final String? employeeId;

  User({
    required this.id,
    required this.username,
    required this.role,
    this.employeeId,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      username: json['username'] as String,
      role: json['role'] is int
          ? json['role']
          : int.tryParse('${json['role']}') ?? 0,
      employeeId: json['employee_id'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'role': role,
    'employee_id': employeeId,
  };

  String encode() => jsonEncode(toJson());

  factory User.decode(String source) => User.fromJson(jsonDecode(source));
}
