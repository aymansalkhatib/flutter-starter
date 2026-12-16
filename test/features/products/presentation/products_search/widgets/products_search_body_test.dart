import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/bloc/view_status.dart';
import 'package:flutter_starter/core/pagination/pagination_state.dart';
import 'package:flutter_starter/core/widgets/app_empty_view.dart';
import 'package:flutter_starter/features/products/presentation/products_search/bloc/products_search_bloc.dart';
import 'package:flutter_starter/features/products/presentation/products_search/bloc/products_search_event.dart';
import 'package:flutter_starter/features/products/presentation/products_search/bloc/products_search_state.dart';
import 'package:flutter_starter/features/products/presentation/products_search/widgets/products_search_body.dart';
import 'package:flutter_starter/features/products/presentation/products_search/widgets/products_search_results.dart';
import 'package:flutter_starter/features/products/presentation/products_search/widgets/products_search_skeleton.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../helpers/fixtures.dart';
import '../../../../../helpers/pump_app.dart';

class MockProductsSearchBloc
    extends MockBloc<ProductsSearchEvent, ProductsSearchState>
    implements ProductsSearchBloc {}

void main() {
  late MockProductsSearchBloc bloc;

  setUp(() => bloc = MockProductsSearchBloc());

  Future<void> pumpBody(WidgetTester tester, ProductsSearchState state) {
    when(() => bloc.state).thenReturn(state);
    return tester.pumpApp(
      BlocProvider<ProductsSearchBloc>.value(
        value: bloc,
        child: const Scaffold(body: ProductsSearchBody()),
      ),
    );
  }

  testWidgets('invites to type before a search', (tester) async {
    await pumpBody(tester, const ProductsSearchState(query: 'p'));

    expect(find.text('What are you looking for?'), findsOneWidget);
  });

  testWidgets('shows a skeleton while searching', (tester) async {
    await pumpBody(
      tester,
      const ProductsSearchState(
        query: 'phone',
        results: PaginationState(status: ViewStatus.loading),
      ),
    );

    expect(find.byType(ProductsSearchSkeleton), findsOneWidget);
  });

  testWidgets('says when nothing matches', (tester) async {
    await pumpBody(
      tester,
      const ProductsSearchState(
        query: 'zzz',
        results: PaginationState(status: ViewStatus.success),
      ),
    );

    expect(find.byType(AppEmptyView), findsOneWidget);
    expect(find.textContaining('“zzz”'), findsOneWidget);
  });

  testWidgets('shows the results with their count', (tester) async {
    await pumpBody(
      tester,
      ProductsSearchState(
        query: 'phone',
        results: PaginationState(
          status: ViewStatus.success,
          items: [Fixtures.productWithId(1)],
          total: 1,
        ),
      ),
    );

    expect(find.byType(ProductsSearchResults), findsOneWidget);
    expect(find.text('1 result'), findsOneWidget);
  });
}
