import 'package:flutter_starter/core/domain/page_result.dart';
import 'package:flutter_starter/core/domain/result.dart';
import 'package:flutter_starter/core/domain/use_case.dart';
import 'package:flutter_starter/features/products/domain/entities/product.dart';
import 'package:flutter_starter/features/products/domain/repositories/products_repository.dart';

final class GetProductsParams {
  const GetProductsParams({required this.offset, required this.limit});

  /// How many products the screen already has.
  final int offset;
  final int limit;
}

class GetProductsUseCase
    implements UseCase<PageResult<Product>, GetProductsParams> {
  const GetProductsUseCase(this._repository);

  final ProductsRepository _repository;

  @override
  Future<Result<PageResult<Product>>> call(GetProductsParams params) =>
      _repository.getProducts(offset: params.offset, limit: params.limit);
}
