import 'package:flutter_starter/core/theme/app_assets.dart';
import 'package:flutter_starter/core/widgets/app_image_viewer_dialog.dart';
import 'package:flutter_starter/core/widgets/app_initials_avatar.dart';
import 'package:flutter_starter/core/widgets/app_network_image.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

// URLs stay empty or null: widget tests never touch the network.
void main() {
  Future<void> pumpImage(WidgetTester tester, AppNetworkImage image) =>
      tester.pumpApp(Scaffold(body: Center(child: image)));

  testWidgets('shows the initials of the fallback name without an image', (
    tester,
  ) async {
    await pumpImage(
      tester,
      const AppNetworkImage(
        url: null,
        fallbackName: 'Ada Lovelace',
        width: 64,
        height: 64,
      ),
    );

    expect(find.byType(AppInitialsAvatar), findsOneWidget);
  });

  testWidgets('prefers the fallback asset to the initials', (tester) async {
    await pumpImage(
      tester,
      const AppNetworkImage(
        url: '',
        fallbackAsset: AppImages.logoMark,
        fallbackName: 'Ada Lovelace',
        width: 64,
        height: 64,
      ),
    );

    expect(find.image(const AssetImage(AppImages.logoMark)), findsOneWidget);
    expect(find.byType(AppInitialsAvatar), findsNothing);
  });

  testWidgets('shows a plain box without an image or a fallback', (
    tester,
  ) async {
    await pumpImage(tester, const AppNetworkImage(url: '', width: 64));

    expect(find.byType(Image), findsNothing);
    expect(find.byType(AppInitialsAvatar), findsNothing);
  });

  testWidgets('offers no full-screen preview without an image', (
    tester,
  ) async {
    await pumpImage(
      tester,
      const AppNetworkImage(url: '', canPreview: true, width: 64, height: 64),
    );

    await tester.longPress(find.byType(AppNetworkImage));
    await tester.pumpAndSettle();

    expect(find.byType(AppImageViewerDialog), findsNothing);
  });
}
