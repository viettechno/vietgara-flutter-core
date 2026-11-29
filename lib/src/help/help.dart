import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../l10n/core_localizations.dart';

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
class HelpButton extends ConsumerWidget {
  const HelpButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = CoreLocalizations.of(context);
    return IconButton(
      icon: const Icon(Icons.help_outline),
      tooltip: l10n.helpTooltip,
      onPressed: () async {
        final router = GoRouter.maybeOf(context);
        final location = router?.state.uri.toString() ?? '/';
        final opened = await ref.read(helpLauncherProvider)(
          helpUri(ref.read(helpPagesProvider), location),
        );
        if (!opened && context.mounted) {
          ScaffoldMessenger.maybeOf(
            context,
          )?.showSnackBar(SnackBar(content: Text(l10n.helpOpenFailed)));
        }
      },
    );
  }
}
