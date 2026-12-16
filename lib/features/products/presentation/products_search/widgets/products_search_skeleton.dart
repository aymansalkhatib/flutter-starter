import 'package:flutter_starter/core/widgets/app_skeleton.dart';
import 'package:flutter_starter/features/products/domain/entities/product.dart';
import 'package:flutter_starter/features/products/presentation/products_search/widgets/products_search_header.dart';
import 'package:flutter_starter/features/products/presentation/shared/widgets/product_grid.dart';
import 'package:material_ui/material_ui.dart';

/// The search running: the real header and grid, with placeholder
/// products, painted as a shimmering skeleton.
class ProductsSearchSkeleton extends StatelessWidget {
  const ProductsSearchSkeleton({super.key});

  static const Product _placeholder = Product(
    id: 0,
    title: 'Placeholder product title',
    description: '',
    category: '',
    price: 100,
    rating: 4.5,
    thumbnailUrl: '',
  );

  static const List<Product> _placeholders = [
    _placeholder,
    _placeholder,
    _placeholder,
    _placeholder,
  ];

  static void _ignore(Product _) {}

  @override
  Widget build(BuildContext context) {
    return const AppSkeleton(
      child: CustomScrollView(
        physics: NeverScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: ProductsSearchHeader(count: 0)),
          ProductGrid(products: _placeholders, onTap: _ignore),
        ],
      ),
    );
  }
}
