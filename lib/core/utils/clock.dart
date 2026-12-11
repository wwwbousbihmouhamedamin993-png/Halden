import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Injectable "now" so date logic is testable.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

extension DateOnly on DateTime {
  DateTime get dateOnly => DateTime(year, month, day);

  /// Whole calendar days from [other] to this date (ignores time of day).
  /// Compared as UTC dates so a daylight-saving shift (23 h / 25 h days)
  /// never changes the count.
  int daysSince(DateTime other) =>
      DateTime.utc(year, month, day).difference(DateTime.utc(other.year, other.month, other.day)).inDays;
}
