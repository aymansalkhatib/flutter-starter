import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/app/app.dart';
import 'package:flutter_starter/app/di/injection.dart';
import 'package:flutter_starter/core/bloc/app_bloc_observer.dart';
import 'package:flutter_starter/core/config/env.dart';
import 'package:flutter_starter/core/widgets/app_search_field.dart';
import 'package:flutter_starter/features/auth/presentation/sign_in/widgets/sign_in_submit_button.dart';
import 'package:flutter_starter/features/products/presentation/product_details/widgets/product_review_tile.dart';
import 'package:flutter_starter/features/products/presentation/products/cubit/products_cubit.dart';
import 'package:flutter_starter/features/products/presentation/products/widgets/products_body.dart';
import 'package:flutter_starter/features/products/presentation/products_search/widgets/products_search_results.dart';
import 'package:flutter_starter/features/products/presentation/shared/widgets/product_card.dart';
import 'package:flutter_starter/features/settings/presentation/settings/widgets/settings_sign_out_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

/// End-to-end smoke test against the real demo backend (DummyJSON).
///
/// make e2e   (an emulator or device must be running; saves screenshots
///             to build/screenshots/)
///
/// Screenshots render the widget tree in-process (no surface conversion),
/// which keeps software-rendered emulators stable; the driver writes them.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final appKey = GlobalKey();
  final screenshots = <String, String>{};

  Future<void> capture(WidgetTester tester, String name) async {
    final boundary =
        tester.renderObject(find.byKey(appKey)) as RenderRepaintBoundary;
    final image = await boundary.toImage(
      pixelRatio: tester.view.devicePixelRatio,
    );
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (png != null) {
      screenshots[name] = base64Encode(png.buffer.asUint8List());
    }
  }

  /// Pumps frames until one of [finders] matches (30 s at most).
  Future<void> pumpUntilAny(WidgetTester tester, List<Finder> finders) async {
    for (var i = 0; i < 150; i++) {
      await tester.pump(const Duration(milliseconds: 200));
      if (finders.any((finder) => finder.evaluate().isNotEmpty)) return;
    }
    throw TestFailure('Timed out waiting for $finders');
  }

  Future<void> pumpUntil(WidgetTester tester, Finder finder) =>
      pumpUntilAny(tester, [finder]);

  /// Lets transitions finish and network images arrive before a screenshot.
  Future<void> settle(WidgetTester tester, {int seconds = 2}) async {
    for (var i = 0; i < seconds * 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  testWidgets(
    'sign in, browse, paginate, details, search, settings, sign out',
    (
      tester,
    ) async {
      // Like bootstrap: the debug console shows every state change.
      Bloc.observer = AppBlocObserver(level: BlocLogLevel.parse(Env.logBloc));
      await configureDependencies();
      await tester.pumpWidget(RepaintBoundary(key: appKey, child: const App()));

      // Splash, then sign-in (or home when a session survived a previous run).
      await tester.pump(const Duration(milliseconds: 600));
      await capture(tester, 'splash');
      await pumpUntilAny(tester, [
        find.byType(SignInSubmitButton),
        find.byType(ProductsBody),
      ]);
      if (find.byType(SignInSubmitButton).evaluate().isNotEmpty) {
        await settle(tester);
        await capture(tester, 'sign_in');
        await tester.tap(find.byType(SignInSubmitButton));
      }

      // Home: the first page arrives, then the next one while scrolling.
      await pumpUntil(tester, find.byType(ProductCard));
      await settle(tester, seconds: 5);
      await capture(tester, 'products');
      final cubit = BlocProvider.of<ProductsCubit>(
        tester.element(find.byType(ProductsBody)),
      );
      final firstPage = cubit.state.products.items.length;
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, -3000),
        4000,
      );
      for (
        var i = 0;
        i < 50 && cubit.state.products.items.length <= firstPage;
        i++
      ) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(cubit.state.products.items.length, greaterThan(firstPage));

      // Details of the first product.
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, 6000),
        6000,
      );
      await settle(tester);
      await tester.tap(find.byType(ProductCard).first);
      // The skeleton reuses the content layout: wait for real reviews.
      await pumpUntil(tester, find.byType(ProductReviewTile));
      await settle(tester, seconds: 4);
      await capture(tester, 'product_details');
      await tester.tap(find.byTooltip('Back'));
      await settle(tester);

      // Search: typing waits for a pause, then the results arrive in pages.
      await tester.tap(find.byTooltip('Search products'));
      await pumpUntil(tester, find.byType(AppSearchField));
      await tester.enterText(find.byType(TextField), 'phone');
      await pumpUntil(tester, find.byType(ProductsSearchResults));
      await settle(tester, seconds: 4);
      await capture(tester, 'products_search');
      await tester.tap(find.byTooltip('Back'));
      await settle(tester);

      // Settings: Arabic and dark theme, then the home screen in Arabic.
      await tester.tap(find.byTooltip('Settings'));
      await pumpUntil(tester, find.text('العربية'));
      await settle(tester);
      await capture(tester, 'settings');
      await tester.tap(find.text('العربية'));
      await pumpUntil(tester, find.text('الإعدادات'));
      await tester.tap(find.text('داكن'));
      await settle(tester);
      await capture(tester, 'settings_ar_dark');
      await tester.tap(find.byType(BackButton));
      await settle(tester, seconds: 3);
      await capture(tester, 'products_ar_dark');

      // Back to English and the system theme, then sign out.
      await tester.tap(find.byType(IconButton).last);
      await pumpUntil(tester, find.text('English'));
      await tester.tap(find.text('English'));
      await pumpUntil(tester, find.text('Settings'));
      await tester.tap(find.text('System default'));
      await settle(tester);
      await tester.ensureVisible(find.byType(SettingsSignOutTile));
      await tester.tap(find.byType(SettingsSignOutTile));
      await pumpUntil(tester, find.byType(AlertDialog));
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Sign out'),
        ),
      );
      await pumpUntil(tester, find.byType(SignInSubmitButton));

      binding.reportData = {'screenshots': screenshots};
    },
  );
}
