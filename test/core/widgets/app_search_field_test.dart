import 'package:flutter_starter/core/widgets/app_search_field.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('reports each change and clears with the button', (
    tester,
  ) async {
    final changes = <String>[];
    await tester.pumpApp(
      Scaffold(
        body: AppSearchField(hint: 'Search', onChanged: changes.add),
      ),
    );
    expect(find.byTooltip('Clear'), findsNothing);

    await tester.enterText(find.byType(TextField), 'phone');
    await tester.pump();
    await tester.tap(find.byTooltip('Clear'));
    await tester.pump();

    expect(changes, ['phone', '']);
    expect(find.text('phone'), findsNothing);
    expect(find.byTooltip('Clear'), findsNothing);
  });
}
