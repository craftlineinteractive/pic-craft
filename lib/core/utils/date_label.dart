import '../constants/app_strings.dart';

/// Builds the date labels used by the History list.
abstract final class DateLabel {
  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// Returns Today, Yesterday or Earlier for [date].
  static String groupLabel(DateTime date, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    if (_sameDay(date, reference)) {
      return AppStrings.groupToday;
    }
    if (_sameDay(date, reference.subtract(const Duration(days: 1)))) {
      return AppStrings.groupYesterday;
    }
    return AppStrings.groupEarlier;
  }

  /// Returns "Today, 4:30 PM", "Yesterday" or "Dec 9" for [date].
  static String entryLabel(DateTime date, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    if (_sameDay(date, reference)) {
      return '${AppStrings.groupToday}, ${timeLabel(date)}';
    }
    if (_sameDay(date, reference.subtract(const Duration(days: 1)))) {
      return AppStrings.groupYesterday;
    }
    return '${_months[date.month - 1]} ${date.day}';
  }

  /// Returns a 12-hour time such as "4:30 PM".
  static String timeLabel(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final suffix = date.hour < 12 ? 'AM' : 'PM';
    return '$hour:$minute $suffix';
  }

  static bool _sameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
