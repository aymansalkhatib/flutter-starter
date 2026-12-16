import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/bloc/view_status.dart';
import 'package:flutter_starter/core/domain/failure.dart';
import 'package:flutter_starter/core/widgets/app_failure_view.dart';
import 'package:flutter_starter/features/products/presentation/product_details/cubit/product_details_cubit.dart';
import 'package:flutter_starter/features/products/presentation/product_details/cubit/product_details_state.dart';
import 'package:flutter_starter/features/products/presentation/product_details/widgets/product_details_content.dart';
import 'package:flutter_starter/features/products/presentation/product_details/widgets/product_details_skeleton.dart';
import 'package:material_ui/material_ui.dart';

/// Picks the view for the current state.
class ProductDetailsBody extends StatelessWidget {
  const ProductDetailsBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
      builder: (context, state) {
        final product = state.product;
        if (product != null) return ProductDetailsContent(product: product);
        return switch (state.status) {
          ViewStatus.initial ||
          ViewStatus.loading ||
          ViewStatus.success => const ProductDetailsSkeleton(),
          ViewStatus.failure => AppFailureView(
            failure: state.failure ?? const UnexpectedFailure(),
            onRetry: context.read<ProductDetailsCubit>().load,
          ),
        };
      },
    );
  }
}
