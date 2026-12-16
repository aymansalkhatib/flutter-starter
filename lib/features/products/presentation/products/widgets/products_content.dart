import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/app/router/app_routes.dart';
import 'package:flutter_starter/core/pagination/pagination_state.dart';
import 'package:flutter_starter/core/widgets/app_infinite_scroll.dart';
import 'package:flutter_starter/core/widgets/app_load_more_footer.dart';
import 'package:flutter_starter/features/products/domain/entities/product.dart';
import 'package:flutter_starter/features/products/presentation/products/cubit/products_cubit.dart';
import 'package:flutter_starter/features/products/presentation/products/widgets/products_header.dart';
import 'package:flutter_starter/features/products/presentation/shared/widgets/product_grid.dart';
import 'package:material_ui/material_ui.dart';

/// The loaded screen: count, grid, and the next page loading as the user
/// scrolls. Pull down to refresh.
class ProductsContent extends StatelessWidget {
  const ProductsContent({required this.page, super.key});

  final PaginationState<Product> page;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductsCubit>();
    return AppInfiniteScroll(
      onLoadMore: cubit.loadMore,
      child: RefreshIndicator(
        onRefresh: cubit.load,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: ProductsHeader(count: page.total ?? page.items.length),
            ),
            ProductGrid(
              products: page.items,
              onTap: (product) =>
                  ProductDetailsRoute(id: product.id).go(context),
            ),
            AppLoadMoreFooter(
              status: page.nextPageStatus,
              onRetry: cubit.retry,
            ),
          ],
        ),
      ),
    );
  }
}
