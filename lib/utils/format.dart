import 'package:intl/intl.dart';

import '../models/app_settings.dart';

String money(double value, Currency currency, {bool signed = false, bool compact = false}) {
  final abs = value.abs();
  final digits = compact && abs >= 1000 ? NumberFormat.compact().format(abs) : NumberFormat('#,##0.00').format(abs);
  final sign = value < 0 ? '-' : (signed && value > 0 ? '+' : '');
  final gap = currency.symbol.length > 1 ? ' ' : '';
  return '$sign${currency.symbol}$gap$digits';
}

String relativeDay(DateTime date, DateTime now) {
  final days = DateTime(now.year, now.month, now.day).difference(DateTime(date.year, date.month, date.day)).inDays;
  if (days == 0) return 'Today';
  if (days == 1) return 'Yesterday';
  if (days > 1 && days < 7) return '$days days ago';
  return DateFormat(date.year == now.year ? 'MMM d' : 'MMM d, y').format(date);
}

String greeting(DateTime now) => now.hour < 12
    ? 'Good morning'
    : now.hour < 17
    ? 'Good afternoon'
    : 'Good evening';

/// Parses a number typed by the user, allowing thousands separators.
double? parseAmount(String text) {
  final value = double.tryParse(text.replaceAll(',', '').trim());
  return value == null || value.isNaN || value.isInfinite ? null : value;
}
