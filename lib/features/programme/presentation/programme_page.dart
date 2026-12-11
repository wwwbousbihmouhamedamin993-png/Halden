import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:halden/app/router/routes.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/adaptive/page_scaffolds.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:halden/features/programme/application/programme_view.dart';
import 'package:halden/features/programme/presentation/widgets/day_sheet.dart';
import 'package:halden/features/programme/presentation/widgets/grid_legend.dart';
import 'package:halden/features/programme/presentation/widgets/month_card.dart';
import 'package:halden/features/programme/presentation/widgets/programme_hero.dart';
import 'package:halden/features/training/application/training_controller.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The 90-day programme: hero progress, three month grids, day details.
class ProgrammePage extends ConsumerWidget {
  const ProgrammePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calendar = ref.watch(programmeCalendarProvider);
    final reduced = Motion.reduced(context);

    Widget stagger(int i, Widget child) => reduced
        ? child
        : child
              .animate(delay: Motion.staggerAt(i))
              .fadeIn(duration: Motion.standard, curve: Motion.easeOut)
              .moveY(begin: 8, end: 0, duration: Motion.standard, curve: Motion.easeOut);

    return TabPage(
      title: 'Programme',
      eyebrow: 'Your 90 days',
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(Insets.gutter, Insets.xs, Insets.gutter, 0),
          sliver: SliverList.list(
            children: [
              stagger(0, ProgrammeHero(calendar: calendar, onCheckIn: () => context.push(Routes.checkIn))),
              if (calendar.currentDay >= 90) ...[
                const SizedBox(height: Insets.md),
                stagger(1, _ReviewBanner(onTap: () => context.push(Routes.day90))),
              ],
              const SizedBox(height: Insets.xl),
              stagger(2, const GridLegend()),
              for (final (i, phase) in ProgrammePhase.all.indexed) ...[
                const SizedBox(height: Insets.md),
                stagger(3 + i, MonthCard(phase: phase, calendar: calendar, onDayTap: (d) => showDaySheet(context, d))),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ReviewBanner extends StatelessWidget {
  const _ReviewBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return HaldenCard(
      onTap: onTap,
      semanticLabel: 'Open your Day 90 review',
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: c.accentSoft, shape: BoxShape.circle),
            child: Icon(LucideIcons.sparkles, size: 20, color: c.brand),
          ),
          const SizedBox(width: Insets.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Your Day 90 review', style: context.text.titleMedium),
                Text('See how far you have come.', style: context.text.bodyMedium!.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
          Icon(LucideIcons.chevronRight, size: 20, color: c.textSecondary),
        ],
      ),
    );
  }
}
