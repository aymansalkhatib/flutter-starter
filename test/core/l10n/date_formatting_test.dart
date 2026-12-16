import 'package:flutter_starter/core/l10n/date_formatting.dart';
import 'package:flutter_starter/core/settings/app_language.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  final now = DateTime(2026, 12, 16, 12);

  Future<BuildContext> contextFor(
    WidgetTester tester,
    AppLanguage language,
  ) async {
    late BuildContext captured;
    await tester.pumpApp(
      Builder(
        builder: (context) {
          captured = context;
          return const SizedBox.shrink();
        },
      ),
      language: language,
    );
    return captured;
  }

  testWidgets('relative times in English', (tester) async {
    final context = await contextFor(tester, AppLanguage.english);

    String ago(Duration elapsed) =>
        context.formatRelative(now.subtract(elapsed), now: now);

    expect(ago(const Duration(seconds: 20)), 'Just now');
    expect(ago(const Duration(minutes: 5)), '5 minutes ago');
    expect(ago(const Duration(hours: 1)), '1 hour ago');
    expect(ago(const Duration(days: 1)), 'Yesterday');
    expect(ago(const Duration(days: 3)), '3 days ago');
    expect(
      ago(const Duration(days: 30)),
      context.formatDate(now.subtract(const Duration(days: 30))),
    );
  });

  testWidgets('relative times use Arabic plural forms', (tester) async {
    final context = await contextFor(tester, AppLanguage.arabic);

    String ago(Duration elapsed) =>
        context.formatRelative(now.subtract(elapsed), now: now);

    expect(ago(const Duration(minutes: 2)), 'منذ دقيقتين');
    expect(ago(const Duration(minutes: 5)), 'منذ 5 دقائق');
    expect(ago(const Duration(hours: 11)), 'منذ 11 ساعة');
  });
}
