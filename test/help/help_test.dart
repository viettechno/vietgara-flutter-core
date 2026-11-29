import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vietgara_core/vietgara_core.dart';

const pages = <HelpPage>[
  ('/quotes/:quoteId', 'bao-gia-sua-chua/gui-va-duyet-bao-gia'),
  ('/quotes', 'bao-gia-sua-chua/tao-bao-gia'),
  ('/more/inventory/receipts', 'kho/nhap-kho'),
];

void main() {
  test('the first pattern a location starts with names the page', () {
    expect(
      helpUri(pages, '/quotes').toString(),
      'https://help.vietgara.vn/bao-gia-sua-chua/tao-bao-gia/',
    );
    expect(
      helpUri(pages, '/quotes/q1').toString(),
      'https://help.vietgara.vn/bao-gia-sua-chua/gui-va-duyet-bao-gia/',
    );
    expect(
      helpUri(pages, '/quotes/q1/edit?tab=2').path,
      '/bao-gia-sua-chua/gui-va-duyet-bao-gia/',
    );
    expect(
      helpUri(pages, '/more/inventory/receipts/r1').path,
      '/kho/nhap-kho/',
    );
  });

  test('an unknown location, or no pages, opens the home of the guide', () {
    expect(
      helpUri(pages, '/more/inventory').toString(),
      'https://help.vietgara.vn/',
    );
    expect(helpUri(pages, '/quotesx').toString(), 'https://help.vietgara.vn/');
    expect(
      helpUri(const [], '/quotes').toString(),
      'https://help.vietgara.vn/',
    );
  });

  Future<List<Uri>> tapHelp(
    WidgetTester tester,
    String location, {
    bool opens = true,
    bool crash = false,
  }) async {
    final opened = <Uri>[];
    final router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(
          path: '/quotes/:quoteId',
          builder: (_, _) =>
              Scaffold(appBar: AppBar(actions: const [HelpButton()])),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          helpPagesProvider.overrideWithValue(pages),
          helpLauncherProvider.overrideWithValue((uri) async {
            opened.add(uri);
            if (crash) throw Exception('no browser');
            return opens;
          }),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('en'),
          localizationsDelegates: CoreLocalizations.localizationsDelegates,
          supportedLocales: CoreLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.tap(find.byTooltip('Help'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    return opened;
  }

  testWidgets('Help opens the page of the current screen', (tester) async {
    final opened = await tapHelp(tester, '/quotes/q1');
    expect(opened.single.path, '/bao-gia-sua-chua/gui-va-duyet-bao-gia/');
  });

  testWidgets('a launcher that throws is said so too', (tester) async {
    await tapHelp(tester, '/quotes/q1', crash: true);
    expect(
      find.text(
        'Could not open the user guide. Visit https://help.vietgara.vn/bao-gia-sua-chua/gui-va-duyet-bao-gia/.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a guide that cannot be opened is said so', (tester) async {
    await tapHelp(tester, '/quotes/q1', opens: false);
    expect(
      find.text(
        'Could not open the user guide. Visit https://help.vietgara.vn/bao-gia-sua-chua/gui-va-duyet-bao-gia/.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a screen opened with push opens its own page', (tester) async {
    final opened = <Uri>[];
    final router = GoRouter(
      initialLocation: '/quotes',
      routes: [
        GoRoute(
          path: '/quotes',
          builder: (context, _) => Scaffold(
            appBar: AppBar(actions: const [HelpButton()]),
            body: TextButton(
              onPressed: () => context.push('/quotes/q1'),
              child: const Text('open'),
            ),
          ),
          routes: [
            GoRoute(
              path: ':quoteId',
              builder: (_, _) =>
                  Scaffold(appBar: AppBar(actions: const [HelpButton()])),
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          helpPagesProvider.overrideWithValue(pages),
          helpLauncherProvider.overrideWithValue((uri) async {
            opened.add(uri);
            return true;
          }),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('en'),
          localizationsDelegates: CoreLocalizations.localizationsDelegates,
          supportedLocales: CoreLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Help').last);
    await tester.pump();
    expect(opened.single.path, '/bao-gia-sua-chua/gui-va-duyet-bao-gia/');
  });

  testWidgets('a screen pushed with Navigator in a shell opens the page of '
      'the location under it', (tester) async {
    // GoRouterState.of loops forever on a MaterialPageRoute inside a
    // StatefulShellRoute branch (go_router 18.1.4): the button must not use it.
    final opened = <Uri>[];
    final router = GoRouter(
      initialLocation: '/quotes/q1',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => shell,
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/quotes',
                  builder: (_, _) => const Scaffold(),
                  routes: [
                    GoRoute(
                      path: ':quoteId',
                      builder: (context, _) => Scaffold(
                        body: TextButton(
                          onPressed: () => Navigator.of(context).push<void>(
                            MaterialPageRoute(
                              builder: (_) => Scaffold(
                                appBar: AppBar(actions: const [HelpButton()]),
                              ),
                            ),
                          ),
                          child: const Text('open'),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          helpPagesProvider.overrideWithValue(pages),
          helpLauncherProvider.overrideWithValue((uri) async {
            opened.add(uri);
            return true;
          }),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('en'),
          localizationsDelegates: CoreLocalizations.localizationsDelegates,
          supportedLocales: CoreLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Help'));
    await tester.pump();
    expect(opened.single.path, '/bao-gia-sua-chua/gui-va-duyet-bao-gia/');
  });

  testWidgets('a screen pushed in a shell branch opens its own page', (
    tester,
  ) async {
    final opened = <Uri>[];
    final router = GoRouter(
      initialLocation: '/quotes',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => shell,
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/quotes',
                  builder: (context, _) => Scaffold(
                    body: TextButton(
                      onPressed: () => context.push('/quotes/q1'),
                      child: const Text('open'),
                    ),
                  ),
                  routes: [
                    GoRoute(
                      path: ':quoteId',
                      builder: (_, _) => Scaffold(
                        appBar: AppBar(actions: const [HelpButton()]),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          helpPagesProvider.overrideWithValue(pages),
          helpLauncherProvider.overrideWithValue((uri) async {
            opened.add(uri);
            return true;
          }),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('en'),
          localizationsDelegates: CoreLocalizations.localizationsDelegates,
          supportedLocales: CoreLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Help'));
    await tester.pump();
    expect(opened.single.path, '/bao-gia-sua-chua/gui-va-duyet-bao-gia/');
  });

  testWidgets('the error page of the router opens the page of its location', (
    tester,
  ) async {
    final opened = <Uri>[];
    final router = GoRouter(
      initialLocation: '/quotes/bad/x',
      routes: [GoRoute(path: '/', builder: (_, _) => const SizedBox())],
      errorBuilder: (_, _) =>
          Scaffold(appBar: AppBar(actions: const [HelpButton()])),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          helpPagesProvider.overrideWithValue(pages),
          helpLauncherProvider.overrideWithValue((uri) async {
            opened.add(uri);
            throw UnimplementedError('no launcher');
          }),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('en'),
          localizationsDelegates: CoreLocalizations.localizationsDelegates,
          supportedLocales: CoreLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.tap(find.byTooltip('Help'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(opened.single.path, '/bao-gia-sua-chua/gui-va-duyet-bao-gia/');
    expect(
      tester.widget<IconButton>(find.byType(IconButton)).onPressed,
      isNotNull,
      reason: 'an Error does not lock the button',
    );
  });
}
