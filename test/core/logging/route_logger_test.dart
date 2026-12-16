import 'package:flutter_starter/core/logging/route_logger.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/captured_logs.dart';

void main() {
  testWidgets(
    'logs the first location, then each navigation with its direction',
    (tester) async {
      final logs = captureLogs();
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const Text('home'),
            routes: [
              GoRoute(
                path: 'details',
                builder: (context, state) => const Text('details'),
              ),
            ],
          ),
          GoRoute(path: '/other', builder: (context, state) => const Text('o')),
        ],
      );
      addTearDown(router.dispose);
      RouteLogger.attach(router);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));

      router.go('/details');
      await tester.pumpAndSettle();
      router.pop();
      await tester.pumpAndSettle();
      router.go('/other');
      await tester.pumpAndSettle();

      final routes = logs.entries.where((entry) => entry.contains('ROUTE'));
      expect(routes.map((e) => e.substring(13)).toList(), [
        'ROUTE → /',
        'ROUTE → /details',
        'ROUTE ← /',
        'ROUTE ⇄ /other',
      ]);
    },
  );

  test('logs a redirect', () {
    final logs = captureLogs();

    RouteLogger.redirect(Uri.parse('/products'), '/sign-in');

    expect(logs.text, contains('↪ /products → /sign-in (redirect)'));
  });

  test('masks sensitive query values', () {
    final logs = captureLogs();

    RouteLogger.redirect(Uri.parse('/reset?token=abc'), '/sign-in');

    expect(logs.text, contains('/reset?token=••••••'));
    expect(logs.text, isNot(contains('abc')));
  });
}
