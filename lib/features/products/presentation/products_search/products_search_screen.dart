import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/di/service_locator.dart';
import 'package:flutter_starter/features/products/presentation/products_search/cubit/products_search_cubit.dart';
import 'package:flutter_starter/features/products/presentation/products_search/widgets/products_search_app_bar.dart';
import 'package:flutter_starter/features/products/presentation/products_search/widgets/products_search_body.dart';
import 'package:material_ui/material_ui.dart';

/// Route: `ProductsSearchRoute` (`/search`).
class ProductsSearchScreen extends StatelessWidget {
  const ProductsSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProductsSearchCubit>(),
      child: const Scaffold(
        appBar: ProductsSearchAppBar(),
        body: ProductsSearchBody(),
      ),
    );
  }
}
