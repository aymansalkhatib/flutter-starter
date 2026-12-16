import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/l10n/failure_message.dart';
import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/widgets/app_snackbar.dart';
import 'package:flutter_starter/features/products/presentation/products/cubit/products_cubit.dart';
import 'package:flutter_starter/features/products/presentation/products/cubit/products_state.dart';
import 'package:material_ui/material_ui.dart';

/// Side effects of [ProductsCubit]. A refresh that fails while products are
/// on screen keeps them and reports the error here; an empty screen shows
/// the error in the body instead.
class ProductsListener extends StatelessWidget {
  const ProductsListener({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProductsCubit, ProductsState>(
      listenWhen: (previous, current) =>
          previous.products.status != current.products.status,
      listener: (context, state) {
        final products = state.products;
        final failure = products.failure;
        if (products.status.isFailure &&
            failure != null &&
            products.items.isNotEmpty) {
          AppSnackbar.showError(context, failure.message(context.l10n));
        }
      },
      child: child,
    );
  }
}
