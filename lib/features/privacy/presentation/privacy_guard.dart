import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/core/brand/halden_flame.dart';
import 'package:halden/core/haptics/haptics.dart';
import 'package:halden/core/theme/app_colors.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/halden_button.dart';
import 'package:halden/core/widgets/halden_lottie.dart';
import 'package:halden/features/privacy/application/privacy_controller.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Wraps the whole app: shows the lock screen when the app lock is on (cold
/// start and after backgrounding) and a neutral forest shield while the app
/// is inactive so the app switcher never shows training content.
class PrivacyGuard extends ConsumerStatefulWidget {
  const PrivacyGuard({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<PrivacyGuard> createState() => _PrivacyGuardState();
}

class _PrivacyGuardState extends ConsumerState<PrivacyGuard> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(
      onInactive: () => ref.read(privacyControllerProvider.notifier).onInactive(),
      onHide: () => ref.read(privacyControllerProvider.notifier).onBackgrounded(),
      onResume: _onResume,
    );
    // Cold start: prompt straight away when the lock is up.
    if (ref.read(privacyControllerProvider).locked) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
    }
  }

  void _onResume() {
    ref.read(privacyControllerProvider.notifier).onResumed();
    if (ref.read(privacyControllerProvider).locked) unawaited(_unlock());
  }

  Future<void> _unlock() async {
    if (!mounted) return;
    final ok = await ref.read(privacyControllerProvider.notifier).unlock();
    if (ok) Haptics.success();
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(privacyControllerProvider);
    final covered = state.locked || state.shielded;
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(excluding: state.locked, child: widget.child),
        IgnorePointer(
          ignoring: !covered,
          child: AnimatedOpacity(
            // Cover instantly when hiding (the OS snapshots right away), fade when revealing.
            duration: covered ? Duration.zero : Motion.standard,
            curve: Motion.easeOut,
            opacity: covered ? 1 : 0,
            child: state.locked ? LockScreen(onUnlock: _unlock, busy: state.authenticating) : const PrivacyShield(),
          ),
        ),
      ],
    );
  }
}

/// Plain forest surface with the flame. Shown over the app in the switcher.
class PrivacyShield extends StatelessWidget {
  const PrivacyShield({super.key});

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: BrandColors.forest,
      child: Center(child: HaldenFlame.onDark(size: 72)),
    );
  }
}

/// Locked state: forest surface, breathing flame, one clear way back in.
class LockScreen extends StatelessWidget {
  const LockScreen({required this.onUnlock, this.busy = false, super.key});

  final VoidCallback onUnlock;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: BrandColors.forest,
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Insets.gutter, 0, Insets.gutter, Insets.xl),
            child: Column(
              children: [
                const Spacer(flex: 3),
                const HaldenLottie(HaldenAnimation.splashFlame, size: 200, onDarkSurface: true),
                const SizedBox(height: Insets.lg),
                Semantics(
                  header: true,
                  child: Text(
                    'Halden is locked',
                    style: context.text.headlineMedium!.copyWith(color: BrandColors.offWhite),
                  ),
                ),
                const SizedBox(height: Insets.xs),
                Text(
                  'Unlock to continue your training.',
                  textAlign: TextAlign.center,
                  style: context.text.bodyLarge!.copyWith(color: BrandColors.offWhite.withValues(alpha: 0.7)),
                ),
                const Spacer(flex: 4),
                HaldenButton(
                  label: 'Unlock',
                  icon: LucideIcons.lockKeyholeOpen,
                  variant: HaldenButtonVariant.accent,
                  onPressed: busy ? null : onUnlock,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
