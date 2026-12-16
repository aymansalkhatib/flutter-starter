import 'package:flutter_starter/core/domain/transfer_progress.dart';
import 'package:flutter_starter/core/settings/app_language.dart';
import 'package:flutter_starter/core/widgets/app_upload_progress.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('shows the percentage and a bar at that value', (tester) async {
    await tester.pumpApp(
      const AppUploadProgress(progress: TransferProgress(45, 100)),
    );

    expect(find.text('45%'), findsOneWidget);
    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, 0.45);
    expect(find.byType(IconButton), findsNothing);
  });

  testWidgets('moves while the size is unknown', (tester) async {
    await tester.pumpApp(
      const AppUploadProgress(progress: TransferProgress(10, -1)),
    );

    expect(find.text('Uploading…'), findsOneWidget);
    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, isNull);
  });

  testWidgets('works in Arabic with a screen reader on', (tester) async {
    final semantics = tester.ensureSemantics();

    await tester.pumpApp(
      const AppUploadProgress(progress: TransferProgress(45, 100)),
      language: AppLanguage.arabic,
    );

    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('cancels', (tester) async {
    var cancelled = false;
    await tester.pumpApp(
      AppUploadProgress(
        progress: const TransferProgress(1, 2),
        onCancel: () => cancelled = true,
      ),
    );

    await tester.tap(find.byTooltip('Cancel'));

    expect(cancelled, isTrue);
  });
}
