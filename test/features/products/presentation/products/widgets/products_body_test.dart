import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/bloc/view_status.dart';
import 'package:flutter_starter/core/domain/failure.dart';
import 'package:flutter_starter/core/pagination/pagination_state.dart';
import 'package:flutter_starter/core/widgets/app_empty_view.dart';
import 'package:flutter_starter/core/widgets/app_failure_view.dart';
import 'package:flutter_starter/features/products/domain/entities/product.dart';
import 'package:flutter_starter/features/products/presentation/products/cubit/products_cubit.dart';
import 'package:flutter_starter/features/products/presentation/products/cubit/products_state.dart';
import 'package:flutter_starter/features/products/presentation/products/widgets/products_body.dart';
import 'package:flutter_starter/features/products/presentation/products/widgets/products_content.dart';
import 'package:flutter_starter/features/products/presentation/products/widgets/products_skeleton.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../helpers/fixtures.dart';
import '../../../../../helpers/pump_app.dart';

class MockProductsCubit extends MockCubit<ProductsState>
    implements ProductsCubit {}

void main() {
  late MockProductsCubit cubit;

  setUp(() {
    cubit = MockProductsCubit();
    when(() => cubit.load()).thenAnswer((_) async {});
    when(() => cubit.loadMore()).thenAnswer((_) async {});
    when(() => cubit.retry()).thenAnswer((_) async {});
  });

  Future<void> pumpBody(
    WidgetTester tester,
    PaginationState<Product> products,
  ) {
    when(() => cubit.state).thenReturn(ProductsState(products: products));
    return tester.pumpApp(
      BlocProvider<ProductsCubit>.value(
        value: cubit,
        child: const Scaffold(body: ProductsBody()),
      ),
    );
  }

  testWidgets('shows a skeleton during the first load', (tester) async {
    await pumpBody(tester, const PaginationState(status: ViewStatus.loading));

    expect(find.byType(ProductsSkeleton), findsOneWidget);
  });

  testWidgets('shows the failure and retries on tap', (tester) async {
    await pumpBody(
      tester,
      const PaginationState(
        status: ViewStatus.failure,
        failure: NetworkFailure(),
      ),
    );

    expect(find.byType(AppFailureView), findsOneWidget);
    await tester.tap(find.text('Try again'));
    verify(() => cubit.retry()).called(1);
  });

  testWidgets('shows the empty state when there is nothing', (tester) async {
    await pumpBody(tester, const PaginationState(status: ViewStatus.success));

    expect(find.byType(AppEmptyView), findsOneWidget);
  });

  testWidgets('keeps products on screen even when a refresh failed', (
    tester,
  ) async {
    await pumpBody(
      tester,
      PaginationState(
        status: ViewStatus.failure,
        items: [Fixtures.product],
        failure: const NetworkFailure(),
      ),
    );

    expect(find.byType(ProductsContent), findsOneWidget);
    expect(find.text('Test backpack'), findsOneWidget);
  });

  testWidgets('a phone screen at 2x text size does not overflow', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(360, 740)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    when(() => cubit.state).thenReturn(
      ProductsState(
        products: PaginationState(
          status: ViewStatus.success,
          items: [for (var id = 1; id <= 6; id++) Fixtures.productWithId(id)],
        ),
      ),
    );

    await tester.pumpApp(
      MediaQuery.withClampedTextScaling(
        minScaleFactor: 2,
        maxScaleFactor: 2,
        child: BlocProvider<ProductsCubit>.value(
          value: cubit,
          child: const Scaffold(body: ProductsBody()),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
