import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../l10n/core_localizations.dart';
import '../widgets/common.dart';

/// The guide page of a screen (FR-WEB-03): a route pattern and the page's
/// path under [AppConfig.helpBaseUrl] (`<section>/<page>` of vietgara-help).
///
/// A pattern matches a location that starts with its segments; `:name`
/// matches any one segment. The first match in the list wins, so a deeper
/// pattern comes before the one it starts with.
typedef HelpPage = (String pattern, String guide);

/// The app's guide pages; each app overrides it in its `ProviderScope`. With
/// none, Help opens the guide's home.
final helpPagesProvider = Provider<List<HelpPage>>((ref) => const []);

/// Opens a URL outside the app; replaced in tests.
final helpLauncherProvider = Provider<Future<bool> Function(Uri)>(
  (ref) =>
      (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

/// Where Help opens at [location]: its guide page, or the guide's home.
Uri helpUri(List<HelpPage> pages, String location) {
  final path = Uri.parse(
    location,
  ).pathSegments.where((s) => s.isNotEmpty).toList();
  for (final (pattern, guide) in pages) {
    if (_matches(pattern, path)) {
      return Uri.parse('${AppConfig.helpBaseUrl}/$guide/');
    }
  }
  return Uri.parse('${AppConfig.helpBaseUrl}/');
}

bool _matches(String pattern, List<String> path) {
  final parts = pattern.split('/').where((s) => s.isNotEmpty).toList();
  if (parts.length > path.length) return false;
  for (var i = 0; i < parts.length; i++) {
    if (!parts[i].startsWith(':') && parts[i] != path[i]) return false;
  }
  return true;
}

/// The Help action of an app bar: opens the guide page of the current
/// screen in the browser.
class HelpButton extends ConsumerStatefulWidget {
  const HelpButton({super.key});

  @override
  ConsumerState<HelpButton> createState() => _HelpButtonState();
}

class _HelpButtonState extends ConsumerState<HelpButton> {
  // A second tap while the browser opens does nothing.
  bool _opening = false;

  /// The location of the screen this button is on: the state of its own
  /// route, so a screen opened with `context.push` names itself. Null when
  /// there is none (the router's error page, no GoRouter): the router's
  /// configuration is read when Help is tapped. Also null on a route pushed
  /// with `Navigator` (not a GoRouter page): `GoRouterState.of` loops forever
  /// there when the route is in a shell branch (go_router 18.1.4), and the
  /// location under it is the screen's.
  static String? _routeLocation(BuildContext context) {
    if (ModalRoute.of(context)?.settings is! Page<Object?>) return null;
    try {
      return GoRouterState.of(context).uri.toString();
    } on Object {
      return null;
    }
  }

  Future<void> _open(String? routeLocation) async {
    if (_opening) return;
    setState(() => _opening = true);
    final l10n = CoreLocalizations.of(context);
    final location =
        routeLocation ??
        GoRouter.maybeOf(
          context,
        )?.routerDelegate.currentConfiguration.uri.toString() ??
        '/';
    final uri = helpUri(ref.read(helpPagesProvider), location);
    var opened = false;
    try {
      opened = await ref.read(helpLauncherProvider)(uri);
    } on Object catch (error) {
      debugPrint('help: could not open $uri: $error');
    } finally {
      if (mounted) setState(() => _opening = false);
    }
    if (!opened && mounted) {
      context.showMessage(l10n.helpOpenFailed(uri.toString()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final location = _routeLocation(context);
    return IconButton(
      icon: const Icon(Icons.help_outline),
      tooltip: CoreLocalizations.of(context).helpTooltip,
      onPressed: _opening ? null : () => _open(location),
    );
  }
}
