import 'package:halden/core/theme/app_colors.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/halden_button.dart';
import 'package:halden/features/onboarding/presentation/widgets/enter.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Hero artwork, one promise, one button.
class WelcomeStep extends StatelessWidget {
  const WelcomeStep({required this.onStart, super.key});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return Column(
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset('assets/images/welcome_hero.jpg', fit: BoxFit.cover, alignment: const Alignment(0, -0.1)),
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0, 0.4, 0.92],
                      colors: [Color(0x00164A3F), Color(0x00164A3F), BrandColors.forest],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Insets.gutter, 0, Insets.gutter, Insets.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Enter(
                index: 0,
                child: Text('STRENGTH THAT HOLDS.', style: text.labelSmall!.copyWith(color: BrandColors.mint)),
              ),
              const SizedBox(height: Insets.xs),
              Enter(
                index: 1,
                child: Text('Welcome to Halden.', style: text.headlineLarge!.copyWith(color: BrandColors.offWhite)),
              ),
              const SizedBox(height: Insets.xs),
              Enter(
                index: 2,
                child: Text(
                  'A calm, 10-minute daily routine for control and performance. Private, at home.',
                  style: text.bodyLarge!.copyWith(color: BrandColors.offWhite.withValues(alpha: 0.8)),
                ),
              ),
              const SizedBox(height: Insets.lg),
              Enter(
                index: 3,
                child: HaldenButton(label: 'Get started', onPressed: onStart, variant: HaldenButtonVariant.accent),
              ),
              const SizedBox(height: Insets.sm),
              Enter(
                index: 4,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(LucideIcons.lock, size: 13, color: BrandColors.offWhite.withValues(alpha: 0.6)),
                    const SizedBox(width: 6),
                    Text(
                      'Discreet on your device. No account needed.',
                      style: text.bodySmall!.copyWith(color: BrandColors.offWhite.withValues(alpha: 0.6)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
