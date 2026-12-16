import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/di/service_locator.dart';
import 'package:flutter_starter/features/products/presentation/product_details/cubit/product_details_cubit.dart';
import 'package:flutter_starter/features/products/presentation/product_details/widgets/product_details_app_bar.dart';
import 'package:flutter_starter/features/products/presentation/product_details/widgets/product_details_body.dart';
import 'package:material_ui/material_ui.dart';

/// Route: `ProductDetailsRoute` (`/products/:id`).
class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({required this.productId, super.key});

  final int productId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProductDetailsCubit>(param1: productId)..load(),
      child: const Scaffold(
        appBar: ProductDetailsAppBar(),
        body: ProductDetailsBody(),
      ),
    );
  }
}
