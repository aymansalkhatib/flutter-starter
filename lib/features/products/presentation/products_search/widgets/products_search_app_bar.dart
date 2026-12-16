import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/widgets/app_search_field.dart';
import 'package:flutter_starter/features/products/presentation/products_search/bloc/products_search_bloc.dart';
import 'package:flutter_starter/features/products/presentation/products_search/bloc/products_search_event.dart';
import 'package:material_ui/material_ui.dart';

/// The search box, in the app bar, focused when the screen opens.
class ProductsSearchAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const ProductsSearchAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ProductsSearchBloc>();
    return AppBar(
      titleSpacing: 0,
      title: AppSearchField(
        hint: context.l10n.productsSearchHint,
        autofocus: true,
        onChanged: (text) => bloc.add(ProductsSearchEvent.queryChanged(text)),
      ),
    );
  }
}
