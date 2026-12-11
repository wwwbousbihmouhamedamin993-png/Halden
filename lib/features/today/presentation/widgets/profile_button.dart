import 'package:go_router/go_router.dart';
import 'package:halden/app/router/routes.dart';
import 'package:halden/core/widgets/pressable.dart';
import 'package:halden/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:material_ui/material_ui.dart';

/// Avatar in the page header; opens the profile.
class ProfileButton extends StatelessWidget {
  const ProfileButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Profile',
      child: Pressable(
        onTap: () => context.push(Routes.profile),
        child: const SizedBox.square(dimension: 48, child: Center(child: ProfileAvatar(size: 38))),
      ),
    );
  }
}
