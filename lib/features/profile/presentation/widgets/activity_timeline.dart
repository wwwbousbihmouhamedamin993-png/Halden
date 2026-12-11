import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/utils/formatters.dart';
import 'package:halden/features/training/domain/training_progress.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Most recent sessions as a calm vertical timeline.
class ActivityTimeline extends StatelessWidget {
  const ActivityTimeline({required this.sessions, super.key});

  /// Newest first.
  final List<SessionLog> sessions;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (sessions.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: Insets.xl),
        child: Text(
          'Your finished sessions will appear here.',
          style: context.text.bodyMedium,
          textAlign: TextAlign.center,
        ),
      );
    }
    return Column(
      children: [
        for (var i = 0; i < sessions.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 32,
                  child: Column(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(color: c.accentSoft, shape: BoxShape.circle),
                        child: Icon(
                          sessions[i].isLibraryPractice ? LucideIcons.dumbbell : LucideIcons.check,
                          size: 14,
                          color: c.brand,
                        ),
                      ),
                      if (i < sessions.length - 1) Expanded(child: Container(width: 1.5, color: c.border)),
                    ],
                  ),
                ),
                const SizedBox(width: Insets.sm),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: Insets.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_title(sessions[i]), style: context.text.titleSmall),
                        const SizedBox(height: 2),
                        Text(
                          '${Formatters.shortDate(sessions[i].completedAt)} · ${sessions[i].minutes} min · '
                          '${sessions[i].exerciseCount} ${sessions[i].exerciseCount == 1 ? 'movement' : 'movements'}',
                          style: context.text.bodySmall!.copyWith(fontFeatures: tabularFigures),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  static String _title(SessionLog s) => s.isLibraryPractice ? 'Library practice' : 'Programme day ${s.programmeDay}';
}
