import 'package:intl/intl.dart';

class DateUtils {
  // Get week start (Monday)
  static DateTime getWeekStart(DateTime date) {
    final weekday = date.weekday;
    return date.subtract(Duration(days: weekday - 1)).copyWith(
      hour: 0,
      minute: 0,
      second: 0,
      millisecond: 0,
      microsecond: 0,
    );
  }

  // Get week end (Sunday)
  static DateTime getWeekEnd(DateTime date) {
    final weekStart = getWeekStart(date);
    return weekStart.add(const Duration(days: 6)).copyWith(
      hour: 23,
      minute: 59,
      second: 59,
    );
  }

  // Get month start
  static DateTime getMonthStart(DateTime date) {
    return DateTime(date.year, date.month, 1);
  }

  // Get month end
  static DateTime getMonthEnd(DateTime date) {
    return DateTime(date.year, date.month + 1, 0).copyWith(
      hour: 23,
      minute: 59,
      second: 59,
    );
  }

  // Check if two dates are the same day
  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  // Calculate days between two dates
  static int daysBetween(DateTime from, DateTime to) {
    from = DateTime(from.year, from.month, from.day);
    to = DateTime(to.year, to.month, to.day);
    return to.difference(from).inDays;
  }

  // Format date for display
  static String formatDate(DateTime date) {
    final now = DateTime.now();
    if (isSameDay(date, now)) {
      return 'Today';
    }
    return DateFormat('MMM d').format(date);
  }

  // Get day abbreviation
  static String getDayAbbreviation(DateTime date) {
    return DateFormat('E').format(date).substring(0, 3);
  }

  // Get week dates starting from Monday
  static List<DateTime> getWeekDates(DateTime date) {
    final weekStart = getWeekStart(date);
    return List.generate(7, (index) => weekStart.add(Duration(days: index)));
  }

  // Get all days in a month
  static List<DateTime?> getMonthDays(DateTime month) {
    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0);
    final daysInMonth = lastDay.day;

    // Calculate padding for the first week
    final firstWeekday = firstDay.weekday;
    final paddingDays = firstWeekday - 1; // Monday = 1

    final days = <DateTime?>[];

    // Add padding nulls
    for (int i = 0; i < paddingDays; i++) {
      days.add(null);
    }

    // Add actual days
    for (int i = 1; i <= daysInMonth; i++) {
      days.add(DateTime(month.year, month.month, i));
    }

    // Add padding to complete the last week
    while (days.length % 7 != 0) {
      days.add(null);
    }

    return days;
  }
}