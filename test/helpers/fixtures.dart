import 'package:flutter_starter/features/products/data/models/product_model.dart';
import 'package:flutter_starter/features/products/data/models/product_review_model.dart';
import 'package:flutter_starter/features/products/data/models/products_page_model.dart';
import 'package:flutter_starter/features/products/domain/entities/product.dart';
import 'package:flutter_starter/features/products/domain/entities/product_review.dart';

/// Shared test data. Keep fixtures small, valid and obviously fake. Image
/// URLs are empty so widget tests never touch the network.
abstract final class Fixtures {
  static final DateTime reviewDate = DateTime.utc(2026, 1, 15);

  static final ProductModel productModel = ProductModel(
    id: 1,
    title: 'Test backpack',
    description: 'A test product.',
    category: 'bags',
    price: 109.95,
    rating: 3.9,
    thumbnail: '',
    reviews: [
      ProductReviewModel(
        reviewerName: 'Test Reviewer',
        rating: 4,
        comment: 'Solid.',
        date: reviewDate,
      ),
    ],
  );

  static final Product product = Product(
    id: 1,
    title: 'Test backpack',
    description: 'A test product.',
    category: 'bags',
    price: 109.95,
    rating: 3.9,
    thumbnailUrl: '',
    reviews: [
      ProductReview(
        reviewerName: 'Test Reviewer',
        rating: 4,
        comment: 'Solid.',
        date: reviewDate,
      ),
    ],
  );

  static Product productWithId(int id) =>
      product.copyWith(id: id, title: 'Test product $id');

  static ProductsPageModel pageModel({
    required int skip,
    required int total,
    int count = 1,
  }) => ProductsPageModel(
    products: [
      for (var i = 0; i < count; i++) productModel.copyWith(id: skip + i + 1),
    ],
    total: total,
    skip: skip,
    limit: 10,
  );
}
