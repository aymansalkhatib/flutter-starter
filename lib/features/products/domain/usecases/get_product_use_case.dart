import 'package:flutter_starter/core/domain/result.dart';
import 'package:flutter_starter/core/domain/use_case.dart';
import 'package:flutter_starter/features/products/domain/entities/product.dart';
import 'package:flutter_starter/features/products/domain/repositories/products_repository.dart';

final class GetProductParams {
  const GetProductParams({required this.id});

  final int id;
}

class GetProductUseCase implements UseCase<Product, GetProductParams> {
  const GetProductUseCase(this._repository);

  final ProductsRepository _repository;

  @override
  Future<Result<Product>> call(GetProductParams params) =>
      _repository.getProduct(params.id);
}
