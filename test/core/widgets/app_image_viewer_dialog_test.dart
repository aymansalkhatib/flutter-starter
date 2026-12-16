import 'package:flutter_starter/core/widgets/app_image_viewer_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  // An empty URL keeps the test off the network; the viewer shows the
  // broken-image icon in its place.
  Future<void> openViewer(WidgetTester tester) async {
    await tester.pumpApp(
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => AppImageViewerDialog.show(context, url: ''),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(TextButton));
    await tester.pumpAndSettle();
  }

  testWidgets('closes on a tap anywhere', (tester) async {
    await openViewer(tester);
    expect(find.byType(AppImageViewerDialog), findsOneWidget);

    await tester.tap(find.byType(InteractiveViewer));
    await tester.pumpAndSettle();

    expect(find.byType(AppImageViewerDialog), findsNothing);
  });

  testWidgets('closes with the close button', (tester) async {
    await openViewer(tester);

    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();

    expect(find.byType(AppImageViewerDialog), findsNothing);
  });
}
