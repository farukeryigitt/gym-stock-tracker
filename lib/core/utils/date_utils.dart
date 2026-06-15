// lib/core/utils/date_utils.dart

import 'package:intl/intl.dart';

class AppDateUtils {
  static final DateFormat _displayFormat = DateFormat('MMM d, yyyy – HH:mm');
  static final DateFormat _shortFormat = DateFormat('MMM d, yyyy');

  static String formatDisplay(DateTime? date) {
    if (date == null) return '—';
    return _displayFormat.format(date);
  }

  static String formatShort(DateTime? date) {
    if (date == null) return '—';
    return _shortFormat.format(date);
  }

  static String toIso(DateTime date) => date.toIso8601String();

  static DateTime fromIso(String iso) => DateTime.parse(iso);
}
