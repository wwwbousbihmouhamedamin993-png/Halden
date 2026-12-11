import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/core/brand/halden_flame.dart';
import 'package:halden/features/profile/application/profile_controller.dart';
import 'package:halden/features/profile/domain/user_profile.dart';
import 'package:material_ui/material_ui.dart';

/// The user's avatar: picked photo, else initial on a calm gradient preset,
/// else the flame mark. Used in the tab bar, profile header and settings.
class ProfileAvatar extends ConsumerWidget {
  const ProfileAvatar({this.size = 40, this.ring, super.key});

  final double size;

  /// Optional outline (e.g. selected state in the tab bar).
  final Color? ring;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileControllerProvider);
    return AvatarView(profile: profile, size: size, ring: ring);
  }
}

class AvatarView extends StatelessWidget {
  const AvatarView({required this.profile, this.size = 40, this.ring, super.key});

  final UserProfile profile;
  final double size;
  final Color? ring;

  @override
  Widget build(BuildContext context) {
    final preset = profile.avatarPreset;
    final path = profile.avatarPath;
    final Widget inner;
    if (path != null && File(path).existsSync()) {
      inner = Image.file(File(path), fit: BoxFit.cover, width: size, height: size, cacheWidth: (size * 3).round());
    } else if (profile.initial.isNotEmpty) {
      inner = Center(
        child: Text(
          profile.initial,
          style: TextStyle(
            fontFamily: 'Manrope',
            fontWeight: FontWeight.w800,
            fontSize: size * 0.42,
            color: preset.foreground,
            decoration: TextDecoration.none,
          ),
        ),
      );
    } else {
      inner = Center(
        child: HaldenFlame(size: size * 0.5, color: preset.foreground),
      );
    }

    return Semantics(
      label: '${profile.displayName} avatar',
      image: true,
      child: Container(
        width: size,
        height: size,
        padding: ring == null ? null : EdgeInsets.all(size >= 80 ? 5 : size * 0.06),
        decoration: ring == null
            ? null
            : BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: ring!, width: size >= 80 ? 2.5 : 1.6),
              ),
        child: ClipOval(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [preset.top, preset.bottom],
              ),
            ),
            child: SizedBox.expand(child: inner),
          ),
        ),
      ),
    );
  }
}
