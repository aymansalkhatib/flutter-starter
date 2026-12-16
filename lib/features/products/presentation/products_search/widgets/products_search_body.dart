import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/bloc/view_status.dart';
import 'package:flutter_starter/core/domain/failure.dart';
import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/widgets/app_empty_view.dart';
import 'package:flutter_starter/core/widgets/app_failure_view.dart';
import 'package:flutter_starter/features/products/presentation/products_search/bloc/products_search_bloc.dart';
import 'package:flutter_starter/features/products/presentation/products_search/bloc/products_search_event.dart';
import 'package:flutter_starter/features/products/presentation/products_search/bloc/products_search_state.dart';
import 'package:flutter_starter/features/products/presentation/products_search/widgets/products_search_results.dart';
import 'package:flutter_starter/features/products/presentation/products_search/widgets/products_search_skeleton.dart';
import 'package:material_ui/material_ui.dart';

/// Picks the view: a hint before the user types, the skeleton while
/// searching, then the results, "no results" or the failure.
class ProductsSearchBody extends StatelessWidget {
  const ProductsSearchBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductsSearchBloc, ProductsSearchState>(
      builder: (context, state) {
        final results = state.results;
        if (results.items.isNotEmpty) {
          return ProductsSearchResults(page: results);
        }
        final l10n = context.l10n;
        if (state.query.length < ProductsSearchBloc.minQueryLength) {
          return AppEmptyView(
            icon: Icons.search,
            title: l10n.productsSearchIdleTitle,
            message: l10n.productsSearchIdleMessage,
          );
        }
        return switch (results.status) {
          ViewStatus.initial ||
          ViewStatus.loading => const ProductsSearchSkeleton(),
          ViewStatus.failure => AppFailureView(
            failure: results.failure ?? const UnexpectedFailure(),
            onRetry: () => context.read<ProductsSearchBloc>().add(
              const ProductsSearchEvent.retried(),
            ),
          ),
          ViewStatus.success => AppEmptyView(
            icon: Icons.search_off,
            title: l10n.productsSearchEmptyTitle,
            message: l10n.productsSearchEmptyMessage(state.query),
          ),
        };
      },
    );
  }
}
