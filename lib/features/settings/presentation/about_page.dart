import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/core/brand/halden_flame.dart';
import 'package:halden/core/theme/app_colors.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/adaptive/page_scaffolds.dart';
import 'package:halden/core/widgets/adaptive/settings_list.dart';
import 'package:halden/features/settings/application/app_info.dart';
import 'package:halden/features/settings/application/external_links.dart';
import 'package:halden/features/settings/presentation/widgets/settings_layout.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Brand, mission, licences and legal links.
class AboutPage extends ConsumerWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final version = ref.watch(appVersionLabelProvider).value ?? '';
    return DetailPage(
      title: 'About',
      largeTitle: false,
      slivers: [
        SettingsBody(
          children: [
            _Masthead(version: version),
            SettingsSection(
              children: [
                SettingsTile.navigation(
                  title: 'Privacy policy',
                  icon: LucideIcons.shieldCheck,
                  onTap: () => launchOrToast(context, ExternalLinks.privacyPolicy),
                ),
                SettingsTile.navigation(
                  title: 'Terms of use',
                  icon: LucideIcons.fileText,
                  onTap: () => launchOrToast(context, ExternalLinks.terms),
                ),
                SettingsTile.navigation(
                  title: 'Website',
                  icon: LucideIcons.globe,
                  onTap: () => launchOrToast(context, ExternalLinks.website),
                ),
                SettingsTile.navigation(
                  title: 'Open-source licences',
                  icon: LucideIcons.scale,
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: 'Halden',
                    applicationVersion: version,
                    applicationIcon: const Padding(padding: EdgeInsets.all(Insets.md), child: HaldenFlame(size: 40)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _Masthead extends StatelessWidget {
  const _Masthead({required this.version});

  final String version;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Insets.xl),
      child: Column(
        children: [
          Container(
            width: 96,
            height: 96,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: BrandColors.forest,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: BrandColors.forest.withValues(alpha: 0.25),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: const HaldenFlame.onDark(size: 54),
          ),
          const SizedBox(height: Insets.lg),
          Semantics(header: true, child: Text('Halden', style: context.text.headlineMedium)),
          if (version.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text('Version $version', style: context.text.bodySmall),
          ],
          const SizedBox(height: Insets.lg),
          Text(
            'A guided training programme for the muscles behind control and performance.',
            textAlign: TextAlign.center,
            style: context.text.bodyLarge!.copyWith(color: context.colors.textPrimary),
          ),
          const SizedBox(height: Insets.xs),
          Text(
            'Ten minutes a day, ninety days, built into whole-body movement. Strength plus release, kept entirely private.',
            textAlign: TextAlign.center,
            style: context.text.bodyMedium,
          ),
        ],
      ),
    );
  }
}
