import 'dart:math' as math;

import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/pressable.dart';
import 'package:halden/features/training/domain/programme_calendar.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// One day in the 90-day grid. Status is carried by shape and icon, never
/// colour alone: done = filled circle with a check, missed = soft circle
/// with a dash, today = filled rounded square, upcoming = hairline circle,
/// check-in = diamond.
class DayCell extends StatelessWidget {
  const DayCell({required this.day, required this.status, required this.onTap, this.isCheckIn = false, super.key});

  final int day;
  final DayStatus status;
  final bool isCheckIn;
  final VoidCallback onTap;

  String get _label {
    final state = switch (status) {
      DayStatus.done => 'completed',
      DayStatus.missed => 'missed',
      DayStatus.today => 'today',
      DayStatus.upcoming => 'upcoming',
    };
    return 'Day $day, $state${isCheckIn ? ', check-in' : ''}';
  }

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      semanticLabel: _label,
      scale: 0.92,
      child: AspectRatio(aspectRatio: 1, child: isCheckIn ? _DiamondCell(day, status) : _RoundCell(day, status)),
    );
  }
}

class _RoundCell extends StatelessWidget {
  const _RoundCell(this.day, this.status);

  final int day;
  final DayStatus status;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final number = context.text.labelLarge!.copyWith(fontFeatures: tabularFigures);
    return switch (status) {
      DayStatus.done => DecoratedBox(
        decoration: BoxDecoration(color: c.brand, shape: BoxShape.circle),
        child: Center(child: Icon(LucideIcons.check, size: 18, color: c.onBrand)),
      ),
      DayStatus.missed => DecoratedBox(
        decoration: BoxDecoration(color: c.surfaceMuted, shape: BoxShape.circle),
        child: Center(child: Icon(LucideIcons.minus, size: 16, color: c.textSecondary)),
      ),
      DayStatus.today => Container(
        decoration: BoxDecoration(
          color: c.accent,
          borderRadius: BorderRadius.circular(Radii.md),
          border: Border.all(color: c.brand, width: 2),
        ),
        child: Center(
          child: Text(
            '$day',
            style: number.copyWith(color: c.onAccent, fontWeight: FontWeight.w800),
          ),
        ),
      ),
      DayStatus.upcoming => DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: c.border, width: 1.4),
        ),
        child: Center(
          child: Text('$day', style: number.copyWith(color: c.textSecondary)),
        ),
      ),
    };
  }
}

class _DiamondCell extends StatelessWidget {
  const _DiamondCell(this.day, this.status);

  final int day;
  final DayStatus status;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final done = status == DayStatus.done;
    final today = status == DayStatus.today;
    final fill = done ? c.brand : (today ? c.accent : c.accentSoft);
    final fg = done ? c.onBrand : (today ? c.onAccent : c.brand);
    return Center(
      child: FractionallySizedBox(
        widthFactor: 0.74,
        heightFactor: 0.74,
        child: Transform.rotate(
          angle: math.pi / 4,
          child: Container(
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(Radii.sm),
              border: Border.all(color: c.brand, width: done ? 0 : 1.6),
            ),
            child: Transform.rotate(
              angle: -math.pi / 4,
              child: Center(child: Icon(done ? LucideIcons.check : LucideIcons.flag, size: 16, color: fg)),
            ),
          ),
        ),
      ),
    );
  }
}
