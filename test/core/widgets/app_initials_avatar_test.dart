import 'package:flutter_starter/core/widgets/app_initials_avatar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('initialsOf', () {
    test('takes the first letter of the first two words', () {
      expect(AppInitialsAvatar.initialsOf('ada lovelace byron'), 'A‌L');
    });

    test('keeps a one-word name to one letter, spaces ignored', () {
      expect(AppInitialsAvatar.initialsOf('  ada  '), 'A');
    });

    test('keeps Arabic letters apart instead of joining them', () {
      expect(AppInitialsAvatar.initialsOf('محمد علي'), 'م‌ع');
    });
  });

  testWidgets('screen readers hear the name, not the letters', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpApp(
      const Scaffold(body: AppInitialsAvatar(name: 'Ada Lovelace')),
    );

    expect(find.bySemanticsLabel('Ada Lovelace'), findsOneWidget);
    semantics.dispose();
  });
}
