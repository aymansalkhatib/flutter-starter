import 'package:dio/dio.dart';
import 'package:flutter_starter/core/domain/page_result.dart';
import 'package:flutter_starter/core/domain/result.dart';
import 'package:flutter_starter/core/error/error_guard.dart';
import 'package:flutter_starter/core/logging/app_logger.dart';
import 'package:flutter_starter/features/products/data/datasources/products_local_data_source.dart';
import 'package:flutter_starter/features/products/data/datasources/products_remote_data_source.dart';
import 'package:flutter_starter/features/products/data/models/products_page_model.dart';
import 'package:flutter_starter/features/products/domain/entities/product.dart';
import 'package:flutter_starter/features/products/domain/repositories/products_repository.dart';

/// Network first. The first page is cached on success and served from the
/// cache when the network fails; search always needs the network; later pages and details need the network,
/// except that a product of the cached first page can be shown offline.
/// The cache never turns a success into a failure: a failed write is
/// logged, an unreadable copy counts as no copy.
class ProductsRepositoryImpl implements ProductsRepository {
  const ProductsRepositoryImpl({required this._remote, required this._local});

  final ProductsRemoteDataSource _remote;
  final ProductsLocalDataSource _local;

  @override
  Future<Result<PageResult<Product>>> getProducts({
    required int offset,
    required int limit,
  }) => guard(() async {
    if (offset > 0) {
      final page = await _remote.fetchProducts(offset: offset, limit: limit);
      return page.toEntity();
    }
    try {
      final page = await _remote.fetchProducts(offset: 0, limit: limit);
      await _saveQuietly(page);
      return page.toEntity();
    } on DioException {
      final cached = _readQuietly();
      if (cached == null) rethrow;
      return cached.toEntity();
    }
  });

  @override
  Future<Result<Product>> getProduct(int id) => guard(() async {
    try {
      final model = await _remote.fetchProduct(id);
      return model.toEntity();
    } on DioException {
      final cached = _readQuietly()?.products
          .where((model) => model.id == id)
          .firstOrNull;
      if (cached == null) rethrow;
      return cached.toEntity();
    }
  });

  @override
  Future<Result<PageResult<Product>>> searchProducts({
    required String query,
    required int offset,
    required int limit,
  }) => guard(() async {
    final page = await _remote.searchProducts(
      query: query,
      offset: offset,
      limit: limit,
    );
    return page.toEntity();
  });

  Future<void> _saveQuietly(ProductsPageModel page) async {
    try {
      await _local.saveFirstPage(page);
    } on Object catch (error) {
      AppLogger.warning('Products cache not saved: ${error.runtimeType}');
    }
  }

  ProductsPageModel? _readQuietly() {
    try {
      return _local.readFirstPage();
    } on Object catch (error) {
      AppLogger.warning('Products cache unreadable: ${error.runtimeType}');
      return null;
    }
  }
}
