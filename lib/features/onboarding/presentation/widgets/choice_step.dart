import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/widgets/option_card.dart';
import 'package:halden/features/onboarding/presentation/widgets/step_layout.dart';
import 'package:material_ui/material_ui.dart';

/// A question with one tappable answer per option. The flow advances on its
/// own shortly after a selection, so there is no Continue button.
class ChoiceStep<T> extends StatelessWidget {
  const ChoiceStep({
    required this.eyebrow,
    required this.title,
    required this.options,
    required this.labelOf,
    required this.selected,
    required this.onSelect,
    this.subtitle,
    this.subtitleOf,
    this.iconOf,
    super.key,
  });

  final String eyebrow;
  final String title;
  final String? subtitle;
  final List<T> options;
  final String Function(T) labelOf;
  final String? Function(T)? subtitleOf;
  final IconData? Function(T)? iconOf;
  final T? selected;
  final ValueChanged<T> onSelect;

  @override
  Widget build(BuildContext context) {
    return StepLayout(
      eyebrow: eyebrow,
      title: title,
      subtitle: subtitle,
      children: [
        for (final option in options)
          Padding(
            padding: const EdgeInsets.only(bottom: Insets.sm),
            child: OptionCard(
              title: labelOf(option),
              subtitle: subtitleOf?.call(option),
              leading: iconOf?.call(option),
              selected: option == selected,
              onTap: () => onSelect(option),
            ),
          ),
      ],
    );
  }
}
