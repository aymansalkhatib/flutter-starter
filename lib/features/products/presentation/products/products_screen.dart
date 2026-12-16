import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/di/service_locator.dart';
import 'package:flutter_starter/features/products/presentation/products/cubit/products_cubit.dart';
import 'package:flutter_starter/features/products/presentation/products/widgets/products_app_bar.dart';
import 'package:flutter_starter/features/products/presentation/products/widgets/products_body.dart';
import 'package:flutter_starter/features/products/presentation/products/widgets/products_listener.dart';
import 'package:material_ui/material_ui.dart';

/// Route: `ProductsRoute` (`/`), the home screen.
class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProductsCubit>()..load(),
      child: const ProductsListener(
        child: Scaffold(appBar: ProductsAppBar(), body: ProductsBody()),
      ),
    );
  }
}
