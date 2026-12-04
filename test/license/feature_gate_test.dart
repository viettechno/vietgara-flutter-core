import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vietgara_core/testing.dart';
import 'package:vietgara_core/vietgara_core.dart';

const withoutReports = PlanFeatures({
  PlanFeature.inventory,
  PlanFeature.receivables,
});

Future<void> pump(
  WidgetTester tester,
  Widget child, {
  PlanFeatures? features = withoutReports,
  void Function(BuildContext)? changePlan,
  String language = 'en',
}) => tester.pumpWidget(
  ProviderScope(
    overrides: <Override>[
      planFeaturesProvider.overrideWithValue(features),
      changePlanActionProvider.overrideWithValue(changePlan),
    ],
    child: MaterialApp(
      locale: Locale(language),
      supportedLocales: CoreLocalizations.supportedLocales,
      localizationsDelegates: const [
        CoreLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: Scaffold(body: child),
    ),
  ),
);

void main() {
  group('PlanFeatures', () {
    test('reads the included features and tolerates unknown ones', () {
      final features = PlanFeatures.fromJson({
        'features': ['FEATURE_INVENTORY', 'FEATURE_NEW'],
      });

      expect(features.includes(PlanFeature.inventory), isTrue);
      expect(features.includes(PlanFeature.reports), isFalse);
      expect(features.includes('FEATURE_NEW'), isTrue);
    });

    test('no features list means none included', () {
      expect(PlanFeatures.fromJson({}).includes(PlanFeature.inventory), false);
    });

    test('labels by code, the code itself when unknown', () async {
      final en = await CoreLocalizations.delegate.load(const Locale('en'));
      final vi = await CoreLocalizations.delegate.load(const Locale('vi'));

      expect(PlanFeature.label(en, PlanFeature.inventory), 'Inventory');
      expect(
        PlanFeature.label(en, PlanFeature.receivables),
        'Receivables and payables',
      );
      expect(PlanFeature.label(vi, PlanFeature.reports), 'Báo cáo');
      expect(PlanFeature.label(en, PlanFeature.booking), 'Booking');
      expect(PlanFeature.label(vi, PlanFeature.booking), 'Đặt lịch');
      expect(PlanFeature.label(en, 'FEATURE_NEW'), 'FEATURE_NEW');
    });
  });

  group('FeatureGate', () {
    testWidgets('shows the child of an included feature', (tester) async {
      await pump(
        tester,
        const FeatureGate(feature: PlanFeature.inventory, child: Text('Stock')),
      );

      expect(find.text('Stock'), findsOneWidget);
      expect(find.byType(UpgradeHint), findsNothing);
    });

    testWidgets('shows the child while the plan is unknown', (tester) async {
      await pump(
        tester,
        const FeatureGate(feature: PlanFeature.reports, child: Text('Report')),
        features: null,
      );

      expect(find.text('Report'), findsOneWidget);
    });

    testWidgets('the owner sees the hint and a Change plan button', (
      tester,
    ) async {
      var opened = 0;
      await pump(
        tester,
        const FeatureGate(feature: PlanFeature.reports, child: Text('Report')),
        changePlan: (_) => opened++,
      );

      expect(find.text('Report'), findsNothing);
      expect(
        find.text('This feature is not included in your plan.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Change plan'));
      expect(opened, 1);
    });

    testWidgets('staff are told to ask the owner and get no button', (
      tester,
    ) async {
      await pump(
        tester,
        const FeatureGate(feature: PlanFeature.reports, child: Text('Report')),
      );

      expect(
        find.textContaining('Ask the garage owner to change the plan.'),
        findsOneWidget,
      );
      expect(find.text('Change plan'), findsNothing);
    });

    testWidgets('the hint is in Vietnamese', (tester) async {
      await pump(
        tester,
        const FeatureGate(feature: PlanFeature.reports, child: Text('Report')),
        changePlan: (_) {},
        language: 'vi',
      );

      expect(
        find.text(
          'Gói dịch vụ hiện tại chưa có tính năng này. Chủ gara có thể nâng cấp gói.',
        ),
        findsOneWidget,
      );
      expect(find.text('Đổi gói'), findsOneWidget);
    });

    testWidgets('a custom hint replaces the default', (tester) async {
      await pump(
        tester,
        const FeatureGate(
          feature: PlanFeature.reports,
          hint: Text('Locked'),
          child: Text('Report'),
        ),
      );

      expect(find.text('Locked'), findsOneWidget);
      expect(find.byType(UpgradeHint), findsNothing);
    });
  });

  group('hasFeatureProvider', () {
    test('is true while unknown and follows the plan', () {
      final unknown = ProviderContainer();
      addTearDown(unknown.dispose);
      expect(unknown.read(hasFeatureProvider(PlanFeature.reports)), isTrue);

      final known = ProviderContainer(
        overrides: [planFeaturesProvider.overrideWithValue(withoutReports)],
      );
      addTearDown(known.dispose);
      expect(known.read(hasFeatureProvider(PlanFeature.reports)), isFalse);
      expect(known.read(hasFeatureProvider(PlanFeature.inventory)), isTrue);
    });
  });

  group('FEATURE_NOT_IN_PLAN', () {
    const refused = ApiException(
      status: 402,
      code: 'FEATURE_NOT_IN_PLAN',
      details: [ApiErrorDetail(field: 'feature', issue: 'reports')],
    );

    test('has the shared text', () async {
      final en = await CoreLocalizations.delegate.load(const Locale('en'));

      expect(
        errorText(en, refused),
        'This feature is not included in your plan.',
      );
      expect(refused.isFeatureNotInPlan, isTrue);
      expect(refused.isLicenseError, isTrue);
    });

    testWidgets('an ErrorView shows the upgrade hint, not a retry', (
      tester,
    ) async {
      await pump(tester, const ErrorView(error: refused));

      expect(find.byType(UpgradeHint), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    });

    testWidgets('another error keeps the retry', (tester) async {
      await pump(
        tester,
        ErrorView(
          error: const ApiException(status: 500, code: 'INTERNAL'),
          onRetry: () {},
        ),
      );

      expect(find.byType(UpgradeHint), findsNothing);
      expect(find.text('Try again'), findsOneWidget);
    });

    test('the client reports plan-dependent errors only', () async {
      final api = FakeApi();
      final client = ApiClient(
        client: api.client,
        tokenStore: MemoryTokenStore(signedInTokens),
        baseUrl: 'https://vietgara.test/api/',
      );
      final seen = <String>[];
      client.onLicenseError = (error) => seen.add(error.code);
      api.on('GET /a', (_) => FakeResponse.error(402, 'FEATURE_NOT_IN_PLAN'));
      api.on(
        'GET /b',
        (_) => FakeResponse.error(402, 'SUBSCRIPTION_SUSPENDED'),
      );
      api.on('GET /c', (_) => FakeResponse.error(404, 'NOT_FOUND'));

      for (final path in ['/a', '/b', '/c']) {
        await expectLater(client.get(path), throwsA(isA<ApiException>()));
      }

      expect(seen, ['FEATURE_NOT_IN_PLAN', 'SUBSCRIPTION_SUSPENDED']);
    });
  });
}
