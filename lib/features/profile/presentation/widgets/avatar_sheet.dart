import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/core/haptics/haptics.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/adaptive/adaptive_dialogs.dart';
import 'package:halden/core/widgets/halden_button.dart';
import 'package:halden/core/widgets/pressable.dart';
import 'package:halden/features/profile/application/profile_controller.dart';
import 'package:halden/features/profile/domain/user_profile.dart';
import 'package:halden/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the "change avatar" sheet: gallery photo, colour preset or remove.
Future<void> showAvatarSheet(BuildContext context) =>
    showAdaptiveSheet<void>(context: context, builder: (_) => const _AvatarSheet());

class _AvatarSheet extends ConsumerWidget {
  const _AvatarSheet();

  Future<void> _pickPhoto(BuildContext context, WidgetRef ref) async {
    final navigator = Navigator.of(context);
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1024, imageQuality: 85);
      if (file == null) return;
      await ref.read(profileControllerProvider.notifier).setAvatarPhoto(file.path);
      Haptics.success();
      navigator.pop();
    } on PlatformException {
      // Permission denied or picker unavailable: keep the sheet open.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileControllerProvider);
    final c = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Profile picture', style: context.text.titleLarge),
        const SizedBox(height: Insets.md),
        HaldenButton.secondary(
          label: 'Choose from gallery',
          icon: LucideIcons.image,
          onPressed: () => unawaited(_pickPhoto(context, ref)),
        ),
        const SizedBox(height: Insets.lg),
        Text('Or pick a colour', style: context.text.labelLarge),
        const SizedBox(height: Insets.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final preset in AvatarPreset.values)
              Semantics(
                label: preset.label,
                selected: profile.avatarPath == null && profile.avatarPreset == preset,
                button: true,
                child: Pressable(
                  onTap: () {
                    ref.read(profileControllerProvider.notifier).setAvatarPreset(preset);
                    Navigator.of(context).pop();
                  },
                  child: AvatarView(
                    profile: profile.copyWith(avatarPreset: preset, avatarPath: () => null),
                    size: 52,
                    ring: profile.avatarPath == null && profile.avatarPreset == preset ? c.brand : null,
                  ),
                ),
              ),
          ],
        ),
        if (profile.avatarPath != null) ...[
          const SizedBox(height: Insets.md),
          HaldenButton.ghost(
            label: 'Remove photo',
            icon: LucideIcons.trash2,
            onPressed: () {
              unawaited(ref.read(profileControllerProvider.notifier).removeAvatarPhoto());
              Navigator.of(context).pop();
            },
          ),
        ],
        const SizedBox(height: Insets.xs),
      ],
    );
  }
}
