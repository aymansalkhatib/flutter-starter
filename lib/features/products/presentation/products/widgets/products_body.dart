import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/bloc/view_status.dart';
import 'package:flutter_starter/core/domain/failure.dart';
import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/widgets/app_empty_view.dart';
import 'package:flutter_starter/core/widgets/app_failure_view.dart';
import 'package:flutter_starter/features/products/presentation/products/cubit/products_cubit.dart';
import 'package:flutter_starter/features/products/presentation/products/cubit/products_state.dart';
import 'package:flutter_starter/features/products/presentation/products/widgets/products_content.dart';
import 'package:flutter_starter/features/products/presentation/products/widgets/products_skeleton.dart';
import 'package:material_ui/material_ui.dart';

/// Picks the view for the current state. Data on screen wins over every
/// status, so a failed refresh never hides products the user already has.
class ProductsBody extends StatelessWidget {
  const ProductsBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductsCubit, ProductsState>(
      builder: (context, state) {
        final products = state.products;
        if (products.items.isNotEmpty) return ProductsContent(page: products);
        final l10n = context.l10n;
        final cubit = context.read<ProductsCubit>();
        return switch (products.status) {
          ViewStatus.initial || ViewStatus.loading => const ProductsSkeleton(),
          ViewStatus.failure => AppFailureView(
            failure: products.failure ?? const UnexpectedFailure(),
            onRetry: cubit.retry,
          ),
          ViewStatus.success => AppEmptyView(
            title: l10n.productsEmptyTitle,
            message: l10n.productsEmptyMessage,
            actionLabel: l10n.commonRetry,
            onAction: cubit.load,
          ),
        };
      },
    );
  }
}
