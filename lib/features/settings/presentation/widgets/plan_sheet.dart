import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/adaptive/adaptive_dialogs.dart';
import 'package:halden/core/widgets/halden_button.dart';
import 'package:halden/core/widgets/option_card.dart';
import 'package:halden/features/subscription/domain/subscription.dart';
import 'package:material_ui/material_ui.dart';

/// Lets the user pick a plan. Resolves to the confirmed plan or null.
// TODO(revenuecat): feed this from store offerings instead of the local enum.
Future<SubscriptionPlan?> pickPlan(BuildContext context, {required SubscriptionPlan? current, required String action}) {
  return showAdaptiveSheet<SubscriptionPlan>(
    context: context,
    builder: (_) => _PlanSheet(current: current, action: action),
  );
}

class _PlanSheet extends StatefulWidget {
  const _PlanSheet({required this.current, required this.action});

  final SubscriptionPlan? current;
  final String action;

  @override
  State<_PlanSheet> createState() => _PlanSheetState();
}

class _PlanSheetState extends State<_PlanSheet> {
  late SubscriptionPlan _selected = widget.current ?? SubscriptionPlan.annual;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Choose your plan', style: context.text.titleLarge),
        const SizedBox(height: Insets.md),
        for (final plan in SubscriptionPlan.values) ...[
          OptionCard(
            title: plan.title,
            subtitle: plan.subtitle,
            selected: _selected == plan,
            onTap: () => setState(() => _selected = plan),
          ),
          const SizedBox(height: Insets.xs),
        ],
        const SizedBox(height: Insets.sm),
        HaldenButton(label: widget.action, onPressed: () => Navigator.of(context, rootNavigator: true).pop(_selected)),
      ],
    );
  }
}
