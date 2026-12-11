import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/halden_button.dart';
import 'package:halden/core/widgets/pressable.dart';
import 'package:halden/features/onboarding/application/onboarding_draft.dart';
import 'package:halden/features/onboarding/presentation/widgets/step_layout.dart';
import 'package:halden/features/profile/domain/user_profile.dart';
import 'package:halden/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:material_ui/material_ui.dart';

/// Optional first name and a calm colour avatar.
class ProfileStep extends ConsumerStatefulWidget {
  const ProfileStep({super.key});

  @override
  ConsumerState<ProfileStep> createState() => _ProfileStepState();
}

class _ProfileStepState extends ConsumerState<ProfileStep> {
  late final TextEditingController _name;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: ref.read(onboardingDraftProvider).answers.name);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.read(onboardingDraftProvider.notifier);
    final answers = ref.watch(onboardingDraftProvider.select((s) => s.answers));
    final c = context.colors;
    return StepLayout(
      eyebrow: 'Make it yours',
      title: 'What should we call you?',
      subtitle: 'Optional. Stays on this device.',
      footer: HaldenButton(label: 'Continue', onPressed: draft.next),
      children: [
        Center(
          child: AvatarView(
            profile: UserProfile(name: answers.name, avatarPreset: answers.avatarPreset),
            size: 96,
          ),
        ),
        const SizedBox(height: Insets.lg),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final preset in AvatarPreset.values)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: _PresetDot(
                  preset: preset,
                  selected: preset == answers.avatarPreset,
                  onTap: () => draft.setAvatar(preset),
                ),
              ),
          ],
        ),
        const SizedBox(height: Insets.xl),
        TextField(
          controller: _name,
          onChanged: draft.setName,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => draft.next(),
          maxLength: 32,
          autocorrect: false,
          style: context.text.bodyLarge,
          decoration: InputDecoration(
            hintText: 'First name or nickname',
            hintStyle: context.text.bodyLarge!.copyWith(color: c.textSecondary),
            counterText: '',
          ),
        ),
      ],
    );
  }
}

class _PresetDot extends StatelessWidget {
  const _PresetDot({required this.preset, required this.selected, required this.onTap});

  final AvatarPreset preset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: preset.label,
      selected: selected,
      child: Pressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: Motion.fast,
          curve: Motion.easeOut,
          width: 48,
          height: 48,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: selected ? c.brand : Colors.transparent, width: 2),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [preset.top, preset.bottom],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
