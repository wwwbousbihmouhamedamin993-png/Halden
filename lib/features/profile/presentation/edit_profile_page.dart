import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:halden/core/haptics/haptics.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/adaptive/adaptive_controls.dart';
import 'package:halden/core/widgets/adaptive/page_scaffolds.dart';
import 'package:halden/core/widgets/halden_button.dart';
import 'package:halden/core/widgets/option_card.dart';
import 'package:halden/core/widgets/pressable.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:halden/features/exercises/domain/exercise.dart';
import 'package:halden/features/profile/application/profile_controller.dart';
import 'package:halden/features/profile/domain/user_profile.dart';
import 'package:halden/features/profile/presentation/widgets/avatar_sheet.dart';
import 'package:halden/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:halden/features/training/domain/training_goal.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Name, picture, goal, starting level and priorities. Choices apply as they
/// are made; the name is committed with Save.
class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  late final TextEditingController _name = TextEditingController(text: ref.read(profileControllerProvider).name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    ref.read(profileControllerProvider.notifier).setName(_name.text);
    Haptics.success();
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileControllerProvider);
    final notifier = ref.read(profileControllerProvider.notifier);
    final c = context.colors;

    return DetailPage(
      title: 'Edit profile',
      largeTitle: false,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(Insets.gutter, Insets.md, Insets.gutter, 0),
          sliver: SliverList.list(
            children: [
              Center(child: _AvatarEditor(onTap: () => showAvatarSheet(context))),
              const SizedBox(height: Insets.xl),
              Text('Name', style: context.text.labelLarge),
              const SizedBox(height: Insets.xs),
              Material(
                type: MaterialType.transparency,
                child: TextField(
                  controller: _name,
                  maxLength: 32,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _save(),
                  decoration: InputDecoration(
                    hintText: 'First name or nickname (optional)',
                    counterText: '',
                    filled: true,
                    fillColor: c.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(Radii.md + 2),
                      borderSide: BorderSide(color: c.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(Radii.md + 2),
                      borderSide: BorderSide(color: c.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(Radii.md + 2),
                      borderSide: BorderSide(color: c.brand, width: 1.6),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: Insets.xl),
              const SectionHeader('Goal'),
              const SizedBox(height: Insets.sm),
              for (final goal in TrainingGoal.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: Insets.xs),
                  child: OptionCard(
                    title: goal.label,
                    subtitle: goal.subtitle,
                    selected: profile.goal == goal,
                    onTap: () => notifier.setGoal(goal),
                  ),
                ),
              const SizedBox(height: Insets.lg),
              const SectionHeader('Starting level'),
              const SizedBox(height: Insets.sm),
              AdaptiveSegmented(
                labels: [for (final l in ExerciseLevel.values) l.label],
                selectedIndex: profile.startingLevel.index,
                onChanged: (i) => notifier.setStartingLevel(ExerciseLevel.values[i]),
              ),
              const SizedBox(height: Insets.xl),
              const SectionHeader('What matters to you'),
              const SizedBox(height: Insets.sm),
              Wrap(
                spacing: Insets.xs,
                runSpacing: Insets.xs,
                children: [
                  for (final p in personalOutcomeOptions)
                    _PriorityChip(
                      label: p,
                      selected: profile.priorities.contains(p),
                      onTap: () => notifier.togglePriority(p),
                    ),
                ],
              ),
              const SizedBox(height: Insets.xl),
              HaldenButton(label: 'Save', onPressed: _save),
            ],
          ),
        ),
      ],
    );
  }
}

class _AvatarEditor extends StatelessWidget {
  const _AvatarEditor({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onTap,
      semanticLabel: 'Change profile picture',
      child: SizedBox(
        width: 116,
        height: 116,
        child: Stack(
          children: [
            Positioned.fill(child: ProfileAvatar(size: 116, ring: c.accent)),
            Positioned(
              right: 2,
              bottom: 2,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: c.brand,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.background, width: 3),
                ),
                child: Icon(LucideIcons.camera, size: 16, color: c.onBrand),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PriorityChip extends StatelessWidget {
  const _PriorityChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      selected: selected,
      child: Pressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: Motion.fast,
          curve: Motion.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: 13),
          decoration: BoxDecoration(
            color: selected ? c.accentSoft : c.surface,
            borderRadius: BorderRadius.circular(Radii.pill),
            border: Border.all(color: selected ? c.brand : c.border, width: selected ? 1.6 : 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[Icon(LucideIcons.check, size: 15, color: c.brand), const SizedBox(width: 6)],
              Text(label, style: context.text.labelLarge),
            ],
          ),
        ),
      ),
    );
  }
}
