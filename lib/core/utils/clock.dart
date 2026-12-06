import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Injectable "now" so date logic is testable.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

extension DateOnly on DateTime {
  DateTime get dateOnly => DateTime(year, month, day);

  /// Whole calendar days from [other] to this date (ignores time of day).
  int daysSince(DateTime other) => dateOnly.difference(other.dateOnly).inDays;
}
