import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/json.dart';
import '../l10n/core_localizations.dart';

/// The codes of the features a plan can leave out (FR-LIC-11, LLD 3.5), as
/// the API writes them. Everything else is core and is never gated. The
/// server may know more codes than this app: treat an unknown code as a code
/// to show, never as an error.
abstract final class PlanFeature {
  static const inventory = 'FEATURE_INVENTORY';
  static const receivables = 'FEATURE_RECEIVABLES';
  static const reports = 'FEATURE_REPORTS';
  static const booking = 'FEATURE_BOOKING';

  /// The label of [code] in the UI language, or the code itself when this
  /// app does not know it (the catalogue comes from the server).
  static String label(CoreLocalizations l10n, String code) => switch (code) {
    inventory => l10n.featureInventory,
    receivables => l10n.featureReceivables,
    reports => l10n.featureReports,
    booking => l10n.featureBooking,
    _ => code,
  };
}

/// The features a garage's plan includes (`features` of
/// `GET /api/v1/garages/{garageId}/entitlements`).
class PlanFeatures {
  const PlanFeatures(this.included);

  factory PlanFeatures.fromJson(Json json) =>
      PlanFeatures(json.strings('features').toSet());

  final Set<String> included;

  bool includes(String feature) => included.contains(feature);
}

/// The selected garage's plan features. The garage lives in each app, so
/// each app overrides this provider; null while unknown (loading, failed, or
/// the garage is locked), when nothing is hidden: the API stays the
/// authority and answers `402 FEATURE_NOT_IN_PLAN`.
final planFeaturesProvider = Provider<PlanFeatures?>((ref) => null);

/// Whether the plan includes [feature]; true while unknown.
final hasFeatureProvider = Provider.family<bool, String>(
  (ref, feature) => ref.watch(planFeaturesProvider)?.includes(feature) ?? true,
);

/// What the upgrade hint offers: the action behind its "Change plan"
/// button, which an app overrides for the garage owner (the only person who
/// can change the plan). Null leaves the staff text and no button.
final changePlanActionProvider = Provider<void Function(BuildContext)?>(
  (ref) => null,
);
