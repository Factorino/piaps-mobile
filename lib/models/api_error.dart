class ApiError {
  final int statusCode;
  final String errorType;
  final String message;
  final dynamic detail;

  ApiError({
    required this.statusCode,
    required this.errorType,
    required this.message,
    this.detail,
  });

  factory ApiError.fromJson(Map<String, dynamic> json, [int? code]) {
    return ApiError(
      statusCode: json['status_code'] ?? code ?? 0,
      errorType: json['error_type'] ?? 'unknown',
      message: json['message'] ?? 'Неизвестная ошибка',
      detail: json['detail'],
    );
  }

  @override
  String toString() => message;
}

class ApiException implements Exception {
  final ApiError error;
  ApiException(this.error);

  @override
  String toString() => error.message;
}
