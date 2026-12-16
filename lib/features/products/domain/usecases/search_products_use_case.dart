import 'package:flutter_starter/core/domain/page_result.dart';
import 'package:flutter_starter/core/domain/result.dart';
import 'package:flutter_starter/core/domain/use_case.dart';
import 'package:flutter_starter/features/products/domain/entities/product.dart';
import 'package:flutter_starter/features/products/domain/repositories/products_repository.dart';

final class SearchProductsParams {
  const SearchProductsParams({
    required this.query,
    required this.offset,
    required this.limit,
  });

  final String query;

  /// How many results the screen already has.
  final int offset;
  final int limit;
}

class SearchProductsUseCase
    implements UseCase<PageResult<Product>, SearchProductsParams> {
  const SearchProductsUseCase(this._repository);

  final ProductsRepository _repository;

  @override
  Future<Result<PageResult<Product>>> call(SearchProductsParams params) =>
      _repository.searchProducts(
        query: params.query,
        offset: params.offset,
        limit: params.limit,
      );
}
