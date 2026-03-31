import 'package:intl/intl.dart';

final _moneyFormat = NumberFormat.currency(
  locale: 'ru_RU',
  symbol: '₽',
  decimalDigits: 2,
);

final _dateFormat = DateFormat('dd.MM.yyyy', 'ru_RU');

final _periodFormat = DateFormat('LLLL yyyy', 'ru_RU');

String formatMoney(double? value) {
  if (value == null) return '—';
  return _moneyFormat.format(value);
}

String formatDate(String? dateStr) {
  if (dateStr == null || dateStr.isEmpty) return '—';
  try {
    return _dateFormat.format(DateTime.parse(dateStr));
  } catch (_) {
    return dateStr;
  }
}

String formatPeriod(String? dateStr) {
  if (dateStr == null || dateStr.isEmpty) return '—';
  try {
    final formatted = _periodFormat.format(DateTime.parse(dateStr));
    // Capitalize first letter
    return formatted[0].toUpperCase() + formatted.substring(1);
  } catch (_) {
    return dateStr;
  }
}

/// Extracts user-friendly error message from Dio errors
String extractErrorMessage(dynamic error) {
  try {
    if (error.response?.data is Map) {
      return (error.response.data as Map)['message'] as String? ??
          'Произошла ошибка';
    }
  } catch (_) {}
  return 'Произошла непредвиденная ошибка';
}
