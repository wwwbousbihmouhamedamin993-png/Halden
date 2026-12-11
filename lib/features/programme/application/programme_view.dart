import 'package:flutter/foundation.dart';

import 'package:halden/features/training/domain/programme_calendar.dart';

/// One 30-day block of the programme.
@immutable
class ProgrammePhase {
  const ProgrammePhase(this.index, this.name, this.focus);

  final int index;
  final String name;
  final String focus;

  int get firstDay => index * ProgrammeCalendar.checkInInterval + 1;
  int get lastDay => (index + 1) * ProgrammeCalendar.checkInInterval;
  String get rangeLabel => 'Days $firstDay–$lastDay';
  String get title => 'Month ${index + 1}';

  static const all = [
    ProgrammePhase(0, 'Foundation', 'Learn the movements and find the rhythm.'),
    ProgrammePhase(1, 'Build', 'Longer holds, steadier control.'),
    ProgrammePhase(2, 'Refine', 'Higher stability, sharper timing.'),
  ];

  /// Phase containing [day] (days past 90 stay in the last phase).
  static ProgrammePhase of(int day) => all[((day - 1) ~/ ProgrammeCalendar.checkInInterval).clamp(0, all.length - 1)];
}

/// "in 14 days", "tomorrow", "today".
String daysUntilLabel(int days) => switch (days) {
  0 => 'today',
  1 => 'tomorrow',
  _ => 'in $days days',
};
