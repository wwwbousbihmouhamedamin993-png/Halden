import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:halden/core/haptics/haptics.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/adaptive/adaptive_controls.dart';
import 'package:halden/core/widgets/halden_button.dart';
import 'package:halden/core/widgets/halden_lottie.dart';
import 'package:halden/core/widgets/option_card.dart';
import 'package:halden/features/progress/application/check_in_draft.dart';
import 'package:halden/features/training/application/training_controller.dart';
import 'package:halden/features/training/domain/check_in.dart';
import 'package:halden/features/training/domain/training_progress.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

const _scale = ['Rarely', 'Occasionally', 'Sometimes', 'Often', 'Consistently'];

/// Two-minute check-in: one question per step, 1–5 rating, saved to scores.
class CheckInPage extends ConsumerStatefulWidget {
  const CheckInPage({super.key});

  @override
  ConsumerState<CheckInPage> createState() => _CheckInPageState();
}

class _CheckInPageState extends ConsumerState<CheckInPage> {
  CheckInResult? _saved;

  Future<void> _submit() async {
    final draft = ref.read(checkInDraftProvider);
    if (!draft.isComplete) return;
    final result = ref.read(trainingControllerProvider.notifier).submitCheckIn(draft.ratings);
    Haptics.success();
    setState(() => _saved = result);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final saved = _saved;
    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: Motion.expressive,
          switchInCurve: Motion.easeOut,
          child: saved != null
              ? _Saved(key: const ValueKey('saved'), result: saved)
              : _Questions(key: const ValueKey('questions'), onSubmit: () => unawaited(_submit())),
        ),
      ),
    );
  }
}

class _Questions extends ConsumerWidget {
  const _Questions({required this.onSubmit, super.key});

  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final draft = ref.watch(checkInDraftProvider);
    final notifier = ref.read(checkInDraftProvider.notifier);
    final reduced = Motion.reduced(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Insets.gutter, Insets.xs, Insets.xs, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Question ${draft.index + 1} of ${CheckInDraft.questions.length}',
                  style: context.text.labelMedium!.copyWith(color: c.textSecondary, fontFeatures: tabularFigures),
                ),
              ),
              AdaptiveIconButton(icon: LucideIcons.x, tooltip: 'Close', onPressed: () => context.pop()),
            ],
          ),
        ),
        Padding(
          padding: Insets.page,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Radii.pill),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: draft.progress),
              duration: reduced ? Duration.zero : Motion.standard,
              curve: Motion.easeOut,
              builder: (_, v, _) =>
                  LinearProgressIndicator(value: v, minHeight: 6, backgroundColor: c.surfaceMuted, color: c.accent),
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(Insets.gutter, Insets.xl, Insets.gutter, Insets.md),
            child: AnimatedSwitcher(
              duration: Motion.standard,
              switchInCurve: Motion.easeOut,
              child: _QuestionBody(key: ValueKey(draft.index), draft: draft, onRate: notifier.rate),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Insets.gutter, 0, Insets.gutter, Insets.md),
          child: Row(
            children: [
              if (!draft.isFirst) ...[
                SizedBox(
                  width: 120,
                  child: HaldenButton.secondary(label: 'Back', onPressed: notifier.back),
                ),
                const SizedBox(width: Insets.sm),
              ],
              Expanded(
                child: HaldenButton(
                  label: draft.isLast ? 'Save check-in' : 'Continue',
                  onPressed: draft.canContinue
                      ? (draft.isLast
                            ? onSubmit
                            : () {
                                Haptics.step();
                                notifier.next();
                              })
                      : null,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuestionBody extends StatelessWidget {
  const _QuestionBody({required this.draft, required this.onRate, super.key});

  final CheckInDraft draft;
  final ValueChanged<int> onRate;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          draft.question.area == CheckInArea.control ? 'CONTROL' : 'STRENGTH',
          style: context.text.labelSmall!.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: Insets.xs),
        Semantics(
          header: true,
          child: Text('How would you rate your…', style: context.text.bodyLarge!.copyWith(color: c.textSecondary)),
        ),
        const SizedBox(height: 4),
        Text(draft.question.prompt, style: context.text.headlineMedium),
        const SizedBox(height: Insets.xl),
        for (var v = CheckInScoring.minRating; v <= CheckInScoring.maxRating; v++) ...[
          OptionCard(
            title: _scale[v - 1],
            selected: draft.rating == v,
            onTap: () {
              Haptics.toggle();
              onRate(v);
            },
            subtitle: '$v of 5',
          ),
          const SizedBox(height: Insets.xs + 2),
        ],
        const SizedBox(height: Insets.xs),
        Text(
          'Think about the last two weeks. There are no right answers.',
          style: context.text.bodyMedium!.copyWith(color: c.textSecondary),
        ),
      ],
    );
  }
}

class _Saved extends StatelessWidget {
  const _Saved({required this.result, super.key});

  final CheckInResult result;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.all(Insets.gutter),
      child: Column(
        children: [
          const Spacer(),
          const HaldenLottie(HaldenAnimation.success, size: 140, repeat: false),
          const SizedBox(height: Insets.md),
          Text('Check-in saved', style: context.text.headlineMedium),
          const SizedBox(height: Insets.xs),
          Text(
            'Day ${result.day} scores are now part of your trend.',
            textAlign: TextAlign.center,
            style: context.text.bodyLarge!.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: Insets.xl),
          Row(
            children: [
              Expanded(
                child: _ScoreTile(label: 'Control', value: result.control),
              ),
              const SizedBox(width: Insets.sm + 2),
              Expanded(
                child: _ScoreTile(label: 'Strength', value: result.strength),
              ),
            ],
          ),
          const Spacer(),
          HaldenButton(label: 'Done', onPressed: () => context.pop()),
        ],
      ),
    );
  }
}

class _ScoreTile extends StatelessWidget {
  const _ScoreTile({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: Insets.lg),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: Radii.card,
        border: Border.all(color: c.border),
      ),
      child: Column(
        children: [
          Text('$value', style: context.text.headlineLarge!.copyWith(fontSize: 38, fontFeatures: tabularFigures)),
          Text(label, style: context.text.bodyMedium!.copyWith(color: c.textSecondary)),
        ],
      ),
    );
  }
}
