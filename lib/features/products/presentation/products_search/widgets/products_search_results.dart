import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/app/router/app_routes.dart';
import 'package:flutter_starter/core/pagination/pagination_state.dart';
import 'package:flutter_starter/core/widgets/app_infinite_scroll.dart';
import 'package:flutter_starter/core/widgets/app_load_more_footer.dart';
import 'package:flutter_starter/features/products/domain/entities/product.dart';
import 'package:flutter_starter/features/products/presentation/products_search/bloc/products_search_bloc.dart';
import 'package:flutter_starter/features/products/presentation/products_search/bloc/products_search_event.dart';
import 'package:flutter_starter/features/products/presentation/products_search/widgets/products_search_header.dart';
import 'package:flutter_starter/features/products/presentation/shared/widgets/product_grid.dart';
import 'package:material_ui/material_ui.dart';

/// The results: their count, the grid, and the next page loading as the
/// user scrolls. A tap opens the product on top of the search, so back
/// returns to the same results.
class ProductsSearchResults extends StatelessWidget {
  const ProductsSearchResults({required this.page, super.key});

  final PaginationState<Product> page;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ProductsSearchBloc>();
    return AppInfiniteScroll(
      onLoadMore: () => bloc.add(const ProductsSearchEvent.nextPageRequested()),
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(
            child: ProductsSearchHeader(count: page.total ?? page.items.length),
          ),
          ProductGrid(
            products: page.items,
            onTap: (product) => ProductDetailsRoute(id: product.id).push<void>(
              context,
            ),
          ),
          AppLoadMoreFooter(
            status: page.nextPageStatus,
            onRetry: () => bloc.add(const ProductsSearchEvent.retried()),
          ),
        ],
      ),
    );
  }
}
