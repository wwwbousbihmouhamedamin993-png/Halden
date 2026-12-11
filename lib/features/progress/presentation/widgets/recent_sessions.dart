import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/utils/formatters.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:halden/features/progress/domain/progress_insights.dart';
import 'package:halden/features/training/domain/training_progress.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class RecentSessions extends StatelessWidget {
  const RecentSessions({required this.sessions, required this.now, super.key});

  final List<SessionLog> sessions;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return HaldenCard(
      padding: const EdgeInsets.symmetric(vertical: Insets.xs),
      child: Column(
        children: [
          for (var i = 0; i < sessions.length; i++) ...[
            if (i > 0) Divider(height: 1, indent: 64, endIndent: Insets.md, color: c.border),
            _Row(log: sessions[i], now: now),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.log, required this.now});

  final SessionLog log;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final title = log.isLibraryPractice ? 'Library practice' : 'Day ${log.programmeDay} session';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: Insets.sm + 2),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: c.accentSoft, shape: BoxShape.circle),
            child: Icon(log.isLibraryPractice ? LucideIcons.bookOpen : LucideIcons.check, size: 16, color: c.brand),
          ),
          const SizedBox(width: Insets.sm + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.titleSmall),
                Text(
                  ProgressInsights.relativeDay(log.completedAt, now, Formatters.shortDate),
                  style: context.text.bodySmall!.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
          Text(
            '${log.minutes} min',
            style: context.text.labelMedium!.copyWith(color: c.textSecondary, fontFeatures: tabularFigures),
          ),
        ],
      ),
    );
  }
}
