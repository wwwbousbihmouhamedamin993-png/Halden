import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/core/haptics/haptics.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/halden_lottie.dart';
import 'package:halden/features/onboarding/application/onboarding_draft.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// A short, honest "building your plan" interlude that moves on by itself.
class PersonalizingStep extends ConsumerStatefulWidget {
  const PersonalizingStep({super.key});

  @override
  ConsumerState<PersonalizingStep> createState() => _PersonalizingStepState();
}

class _PersonalizingStepState extends ConsumerState<PersonalizingStep> with SingleTickerProviderStateMixin {
  late final AnimationController _progress;

  @override
  void initState() {
    super.initState();
    _progress = AnimationController(vsync: this, duration: const Duration(milliseconds: 4400))
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          Haptics.success();
          Future<void>.delayed(const Duration(milliseconds: 600), () {
            if (mounted) ref.read(onboardingDraftProvider.notifier).next();
          });
        }
      })
      ..forward();
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final goal = ref.watch(onboardingDraftProvider.select((s) => s.answers.goal));
    final items = [
      'Calibrating your starting Control and Strength scores',
      'Balancing release and strength for "${goal.label.toLowerCase()}"',
      'Scheduling check-ins at days 30, 60 and 90',
      'Building your 90-day private programme',
    ];
    final c = context.colors;
    return Padding(
      padding: Insets.page,
      child: AnimatedBuilder(
        animation: _progress,
        builder: (context, _) {
          final p = _progress.value;
          final done = (p * items.length).floor().clamp(0, items.length);
          return Column(
            children: [
              const Spacer(flex: 2),
              const HaldenLottie(HaldenAnimation.personalizing, size: 200),
              const SizedBox(height: Insets.lg),
              AnimatedSwitcher(
                duration: Motion.standard,
                child: Text(
                  done >= items.length ? 'Your 90-day plan is ready.' : 'Personalising your plan',
                  key: ValueKey(done >= items.length),
                  textAlign: TextAlign.center,
                  style: context.text.headlineMedium,
                ),
              ),
              const SizedBox(height: Insets.lg),
              ClipRRect(
                borderRadius: BorderRadius.circular(Radii.pill),
                child: LinearProgressIndicator(
                  value: Curves.easeInOut.transform(p),
                  minHeight: 6,
                  backgroundColor: c.surfaceMuted,
                  color: c.brand,
                ),
              ),
              const SizedBox(height: Insets.xl),
              for (var i = 0; i < items.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: Insets.sm),
                  child: _CheckRow(text: items[i], done: i < done),
                ),
              const Spacer(flex: 3),
            ],
          );
        },
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.text, required this.done});

  final String text;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        AnimatedContainer(
          duration: Motion.standard,
          curve: Motion.easeOut,
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? c.brand : Colors.transparent,
            border: Border.all(color: done ? c.brand : c.textSecondary.withValues(alpha: 0.35), width: 1.6),
          ),
          child: done ? Icon(LucideIcons.check, size: 14, color: c.onBrand) : null,
        ),
        const SizedBox(width: Insets.sm),
        Expanded(
          child: AnimatedDefaultTextStyle(
            duration: Motion.standard,
            style: context.text.bodyMedium!.copyWith(color: done ? c.textPrimary : c.textSecondary),
            child: Text(text),
          ),
        ),
      ],
    );
  }
}
