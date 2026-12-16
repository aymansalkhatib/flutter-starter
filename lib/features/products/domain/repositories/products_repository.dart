import 'package:flutter_starter/core/domain/page_result.dart';
import 'package:flutter_starter/core/domain/result.dart';
import 'package:flutter_starter/features/products/domain/entities/product.dart';

abstract interface class ProductsRepository {
  /// One page of products. The first page (offset 0) falls back to the last
  /// saved copy when the network fails; later pages need the network.
  Future<Result<PageResult<Product>>> getProducts({
    required int offset,
    required int limit,
  });

  /// One product, or its saved copy when the network fails.
  Future<Result<Product>> getProduct(int id);

  /// Products matching [query], one page at a time, from the network. A new
  /// search cancels the previous one still running, which then ends with
  /// `CancelledFailure`.
  Future<Result<PageResult<Product>>> searchProducts({
    required String query,
    required int offset,
    required int limit,
  });
}
