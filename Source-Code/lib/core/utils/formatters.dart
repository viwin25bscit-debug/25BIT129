import 'package:intl/intl.dart';

/// Shared formatting helpers for dates, countdowns, and currency values.
class Formatters {
  Formatters._();

  static final DateFormat _shortDate = DateFormat('MMM d');
  static final DateFormat _fullDate = DateFormat('MMM d, yyyy');

  static String dateRange(DateTime start, DateTime end) {
    if (start.year == end.year && start.month == end.month) {
      return '${_shortDate.format(start)}–${end.day}, ${end.year}';
    }
    if (start.year == end.year) {
      return '${_shortDate.format(start)} – ${_shortDate.format(end)}, ${end.year}';
    }
    return '${_fullDate.format(start)} – ${_fullDate.format(end)}';
  }

  static String shortDate(DateTime date) => _shortDate.format(date);

  static String fullDate(DateTime date) => _fullDate.format(date);

  static String countdownLabel(DateTime start, DateTime end, {DateTime? now}) {
    final today = _dateOnly(now ?? DateTime.now());
    final startDay = _dateOnly(start);
    final endDay = _dateOnly(end);

    if (today.isAfter(endDay)) {
      return 'Completed';
    }
    if (!today.isBefore(startDay)) {
      final dayNumber = today.difference(startDay).inDays + 1;
      return 'Day $dayNumber in progress';
    }
    final daysLeft = startDay.difference(today).inDays;
    if (daysLeft == 1) return 'Starts tomorrow';
    return 'In $daysLeft days';
  }

  static String currency(double amount, {String symbol = r'$'}) {
    final formatted = NumberFormat('#,##0.##').format(amount);
    return '$symbol$formatted';
  }

  static DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);
}
