import 'package:flutter_starter/core/logging/app_logger.dart';
import 'package:flutter_starter/core/logging/log_masking.dart';
import 'package:flutter_starter/core/logging/log_style.dart';
import 'package:go_router/go_router.dart';

/// Shows every navigation in the debug console, with its direction:
///
/// ```
/// ROUTE ↪ /products → /sign-in?from=%2Fproducts (redirect)
/// ROUTE → /products/3
/// ROUTE ← /products
/// ROUTE ⇄ /settings
/// ```
///
/// `→` opened a page on top, `←` went back, `⇄` replaced the stack
/// (`go`). Sensitive query values (a reset `token`) are masked.
/// `createRouter` attaches it in debug builds.
abstract final class RouteLogger {
  static void attach(GoRouter router) {
    final delegate = router.routerDelegate;
    var previous = delegate.currentConfiguration;
    delegate.addListener(() {
      final current = delegate.currentConfiguration;
      final location = '${current.uri}';
      if (location == '${previous.uri}' || location.isEmpty) return;
      final depth = current.matches.length - previous.matches.length;
      final arrow = depth > 0
          ? LogStyle.green('→')
          : depth < 0
          ? LogStyle.yellow('←')
          : LogStyle.blue('⇄');
      _trace('$arrow ${LogStyle.bold(LogMasking.url(current.uri))}');
      previous = current;
    });
  }

  /// A guard sent [from] somewhere else.
  static void redirect(Uri from, String to) => _trace(
    '${LogStyle.magenta('↪')} ${LogMasking.url(from)} ${LogStyle.grey('→')} '
    '${LogStyle.bold(LogMasking.url(Uri.parse(to)))} ${LogStyle.grey('(redirect)')}',
  );

  static void _trace(String message) =>
      AppLogger.trace(LogStyle.cyan('ROUTE'), message);
}
