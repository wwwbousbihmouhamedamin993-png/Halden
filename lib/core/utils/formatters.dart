/// Formatting helpers that stay locale-light until i18n lands.
abstract final class Formatters {
  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  /// "Mar 4, 2027"
  static String date(DateTime d) => '${_months[d.month - 1]} ${d.day}, ${d.year}';

  /// "Mar 4"
  static String shortDate(DateTime d) => '${_months[d.month - 1]} ${d.day}';

  /// "0:45"
  static String seconds(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  /// "08:00" from minutes after midnight (24h, discreet and unambiguous).
  static String timeOfDay(int minutesAfterMidnight, {bool use24h = false}) {
    final h = minutesAfterMidnight ~/ 60;
    final m = minutesAfterMidnight % 60;
    if (use24h) return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
    final period = h < 12 ? 'AM' : 'PM';
    final h12 = h % 12 == 0 ? 12 : h % 12;
    return '$h12:${m.toString().padLeft(2, '0')} $period';
  }
}
