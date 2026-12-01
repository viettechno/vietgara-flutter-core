import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/common.dart';
import 'plan_features.dart';

/// Shows [child] when the plan includes [feature], else [hint] (by default
/// the [UpgradeHint]). Wrap the route of a gated module in it so a deep link
/// shows the hint, not a broken page. While the plan is unknown the child
/// shows as usual.
class FeatureGate extends ConsumerWidget {
  const FeatureGate({
    super.key,
    required this.feature,
    required this.child,
    this.hint,
  });

  final String feature;
  final Widget child;
  final Widget? hint;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(hasFeatureProvider(feature))
      ? child
      : hint ?? const UpgradeHint();
}

/// "This feature is not included in your plan." The garage owner gets a
/// "Change plan" button ([changePlanActionProvider]); staff are told to ask
/// the owner and get no button.
class UpgradeHint extends ConsumerWidget {
  const UpgradeHint({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.coreL10n;
    final changePlan = ref.watch(changePlanActionProvider);
    return MessageView(
      icon: Icons.lock_outline,
      message: changePlan == null
          ? '${l10n.errorFeatureNotInPlan}\n${l10n.featureAskOwner}'
          : l10n.errorFeatureNotInPlan,
      actionLabel: l10n.actionChangePlan,
      onAction: changePlan == null ? null : () => changePlan(context),
    );
  }
}
