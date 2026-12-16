import 'package:flutter_starter/core/widgets/app_skeleton.dart';
import 'package:flutter_starter/features/products/domain/entities/product.dart';
import 'package:flutter_starter/features/products/presentation/product_details/widgets/product_details_content.dart';
import 'package:material_ui/material_ui.dart';

/// The loading state: the real layout with a placeholder product.
class ProductDetailsSkeleton extends StatelessWidget {
  const ProductDetailsSkeleton({super.key});

  static const Product _placeholder = Product(
    id: 0,
    title: 'Placeholder product title',
    description:
        'A placeholder description long enough to fill two or three lines '
        'of text while the real product loads.',
    category: 'category',
    price: 100,
    rating: 4.5,
    thumbnailUrl: '',
  );

  @override
  Widget build(BuildContext context) {
    return const AppSkeleton(
      child: ProductDetailsContent(product: _placeholder),
    );
  }
}
