import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:halden/core/haptics/haptics.dart';
import 'package:halden/core/theme/app_colors.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/adaptive/adaptive_controls.dart';
import 'package:halden/core/widgets/adaptive/adaptive_dialogs.dart';
import 'package:halden/core/widgets/halden_button.dart';
import 'package:halden/core/widgets/hold_to_confirm_button.dart';
import 'package:halden/features/session/application/session_controller.dart';
import 'package:halden/features/session/domain/session_request.dart';
import 'package:halden/features/session/domain/session_state.dart';
import 'package:halden/features/session/domain/session_timeline.dart';
import 'package:halden/features/session/presentation/widgets/active_stage.dart';
import 'package:halden/features/session/presentation/widgets/complete_stage.dart';
import 'package:halden/features/session/presentation/widgets/pre_video_stage.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Full-screen guided session: technique video, guided timer, completion.
/// Always rendered on the dark forest surface, in both themes.
class SessionPlayerPage extends ConsumerWidget {
  const SessionPlayerPage({required this.request, super.key});

  final SessionRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = sessionControllerProvider(request);
    final stage = ref.watch(provider.select((s) => s.stage));
    final index = ref.watch(provider.select((s) => s.index));
    final total = ref.watch(provider.select((s) => s.exercises.length));

    // Haptics: a pulse on each phase change, a tick on the last seconds of a hold.
    ref
      ..listen<TimerStep?>(provider.select((s) => s.position?.step), (prev, next) {
        if (next != null && !identical(prev, next)) Haptics.phase();
      })
      ..listen<TimerPosition?>(provider.select((s) => s.position), (prev, next) {
        if (next != null &&
            next.phase == TimerPhase.hold &&
            next.remaining <= 3 &&
            next.step.seconds > 3 &&
            prev?.step == next.step) {
          Haptics.tap();
        }
      })
      ..listen<SessionStage>(provider.select((s) => s.stage), (prev, next) {
        if (next == SessionStage.complete) Haptics.success();
      });

    final complete = stage == SessionStage.complete;

    return Theme(
      data: Theme.of(context).copyWith(brightness: Brightness.dark),
      child: Scaffold(
        backgroundColor: BrandColors.nightForest,
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [BrandColors.forest, BrandColors.forestDeep, BrandColors.nightForest],
              stops: [0, 0.55, 1],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                if (!complete) _TopBar(index: index, total: total, onClose: () => unawaited(_confirmEnd(context, ref))),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: Motion.expressive,
                    switchInCurve: Motion.easeOut,
                    switchOutCurve: Motion.easeOut,
                    child: KeyedSubtree(
                      key: ValueKey((stage, index)),
                      child: switch (stage) {
                        SessionStage.preVideo => PreVideoStage(request: request),
                        SessionStage.active => ActiveStage(request: request),
                        SessionStage.complete => CompleteStage(request: request, onDone: () => context.pop()),
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmEnd(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(sessionControllerProvider(request).notifier);
    final wasPaused = ref.read(sessionControllerProvider(request)).paused;
    controller.setPaused(value: true);
    final ended = await showAdaptiveSheet<bool>(context: context, builder: (_) => const _EndEarlySheet());
    if (!context.mounted) return;
    if (ended ?? false) {
      context.pop();
    } else {
      controller.setPaused(value: wasPaused);
    }
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.index, required this.total, required this.onClose});

  final int index;
  final int total;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Insets.md, Insets.xs, Insets.md, Insets.xs),
      child: Column(
        children: [
          Row(
            children: [
              AdaptiveIconButton(
                icon: LucideIcons.x,
                tooltip: 'Close session',
                onDarkSurface: true,
                onPressed: onClose,
              ),
              Expanded(
                child: Text(
                  total > 1 ? 'Exercise ${index + 1} of $total' : 'Practice',
                  textAlign: TextAlign.center,
                  style: context.text.labelLarge!.copyWith(
                    color: BrandColors.offWhite.withValues(alpha: 0.78),
                    fontFeatures: tabularFigures,
                  ),
                ),
              ),
              const SizedBox(width: 44),
            ],
          ),
          if (total > 1) ...[
            const SizedBox(height: Insets.xs),
            Row(
              children: [
                for (var i = 0; i < total; i++)
                  Expanded(
                    child: AnimatedContainer(
                      duration: Motion.standard,
                      curve: Motion.easeOut,
                      height: 4,
                      margin: EdgeInsets.only(right: i == total - 1 ? 0 : 4),
                      decoration: BoxDecoration(
                        color: i <= index ? BrandColors.mint : BrandColors.offWhite.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(Radii.pill),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _EndEarlySheet extends StatelessWidget {
  const _EndEarlySheet();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: Insets.xs),
        Text('End session early?', style: context.text.titleLarge, textAlign: TextAlign.center),
        const SizedBox(height: Insets.xs),
        Text(
          'Your session will not be logged unless you complete it. Hold the button to leave.',
          style: context.text.bodyMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: Insets.lg),
        HoldToConfirmButton(
          label: 'Hold to end session',
          holdingLabel: 'Ending session…',
          onConfirmed: () => Navigator.of(context).pop(true),
        ),
        const SizedBox(height: Insets.xs),
        HaldenButton.ghost(label: 'Keep training', onPressed: () => Navigator.of(context).pop(false)),
      ],
    );
  }
}
