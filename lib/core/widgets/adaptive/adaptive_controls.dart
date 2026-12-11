import 'package:halden/core/haptics/haptics.dart';
import 'package:halden/core/theme/app_colors.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart'
    show GlassIconButton, GlassSegment, GlassSegmentedControl, GlassSwitch;
import 'package:material_ui/material_ui.dart';

/// Switch: Liquid Glass on iOS, Material 3 on Android.
class AdaptiveSwitch extends StatelessWidget {
  const AdaptiveSwitch({required this.value, required this.onChanged, this.semanticLabel, super.key});

  final bool value;
  final ValueChanged<bool>? onChanged;

  ValueChanged<bool>? get _withHaptic => onChanged == null
      ? null
      : (v) {
          Haptics.toggle();
          onChanged!(v);
        };
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    if (context.useGlass) {
      return GlassSwitch(
        value: value,
        onChanged: _withHaptic,
        activeColor: context.colors.brand,
        semanticLabel: semanticLabel,
      );
    }
    return Semantics(
      label: semanticLabel,
      child: Switch(value: value, onChanged: _withHaptic),
    );
  }
}

/// Segmented control over a small set of [labels], index based.
class AdaptiveSegmented extends StatelessWidget {
  const AdaptiveSegmented({required this.labels, required this.selectedIndex, required this.onChanged, super.key});

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  void _select(int index) {
    if (index == selectedIndex) return;
    Haptics.toggle();
    onChanged(index);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (context.useGlass) {
      return GlassSegmentedControl(
        segments: [for (final l in labels) GlassSegment(label: l)],
        selectedIndex: selectedIndex,
        onSegmentSelected: _select,
        height: 44,
        selectedTextStyle: context.text.labelLarge!.copyWith(color: c.textPrimary),
        unselectedTextStyle: context.text.labelLarge!.copyWith(color: c.textSecondary),
      );
    }
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<int>(
        showSelectedIcon: false,
        segments: [
          for (var i = 0; i < labels.length; i++) ButtonSegment(value: i, label: Text(labels[i], maxLines: 1)),
        ],
        selected: {selectedIndex},
        onSelectionChanged: (s) => _select(s.first),
      ),
    );
  }
}

/// Circular chrome button (close, back, favourite). On iOS this is a glass
/// button; on Android a tonal icon button.
class AdaptiveIconButton extends StatelessWidget {
  const AdaptiveIconButton({
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.onDarkSurface = false,
    this.iconColor,
    this.size = 44,
    super.key,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;

  /// Light icon over forest / video surfaces.
  final bool onDarkSurface;
  final Color? iconColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = iconColor ?? (onDarkSurface ? BrandColors.offWhite : c.textPrimary);
    if (context.useGlass) {
      return GlassIconButton(
        icon: Icon(icon, size: 20, color: fg),
        onPressed: onPressed,
        size: size,
        semanticLabel: tooltip,
      );
    }
    return IconButton.filledTonal(
      tooltip: tooltip,
      onPressed: onPressed,
      iconSize: 20,
      style: IconButton.styleFrom(
        minimumSize: Size.square(size),
        backgroundColor: onDarkSurface ? Colors.white.withValues(alpha: 0.14) : c.surface.withValues(alpha: 0.92),
        foregroundColor: fg,
      ),
      icon: Icon(icon),
    );
  }
}
