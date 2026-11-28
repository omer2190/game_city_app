import 'package:intl/intl.dart';

/// Formatting helpers shared by the game details widgets.

DateTime? tryParseDate(String value) {
  try {
    return DateTime.parse(value);
  } catch (_) {
    return null;
  }
}

String formatDate(String value) {
  final date = tryParseDate(value);
  if (date == null) return value;
  return DateFormat('yyyy/MM/dd', 'ar').format(date);
}

String formatPrice(double price) {
  return NumberFormat('#0.00').format(price);
}

String sourceName(String source) {
  switch (source) {
    case 'global':
      return 'عالمي';
    case 'discounted':
      return 'تخفيض';
    case 'free':
      return 'مجاني';
    default:
      return source;
  }
}
