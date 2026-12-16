import 'package:flutter_starter/core/network/api_client.dart';
import 'package:flutter_starter/features/products/data/models/product_model.dart';
import 'package:flutter_starter/features/products/data/models/products_page_model.dart';

abstract interface class ProductsRemoteDataSource {
  Future<ProductsPageModel> fetchProducts({
    required int offset,
    required int limit,
  });

  Future<ProductModel> fetchProduct(int id);

  /// Cancels the previous search if it still runs: only the newest query's
  /// answer matters.
  Future<ProductsPageModel> searchProducts({
    required String query,
    required int offset,
    required int limit,
  });
}

class ProductsRemoteDataSourceImpl implements ProductsRemoteDataSource {
  ProductsRemoteDataSourceImpl(this._api);

  final ApiClient _api;

  /// The search request still running, if any.
  CancelSignal? _search;

  /// DummyJSON serves any resource under `/auth/` only with a valid session
  /// token, so the demo exercises the token refresh. A real API: the plain
  /// resource path.
  static const String _productsPath = '/auth/products';

  @override
  Future<ProductsPageModel> fetchProducts({
    required int offset,
    required int limit,
  }) async {
    final json = await _api.get<Map<String, dynamic>>(
      _productsPath,
      query: {'limit': limit, 'skip': offset},
    );
    return ProductsPageModel.fromJson(json);
  }

  @override
  Future<ProductModel> fetchProduct(int id) async {
    final json = await _api.get<Map<String, dynamic>>('$_productsPath/$id');
    return ProductModel.fromJson(json);
  }

  @override
  Future<ProductsPageModel> searchProducts({
    required String query,
    required int offset,
    required int limit,
  }) async {
    _search?.cancel();
    final cancel = _search = CancelSignal();
    final json = await _api.get<Map<String, dynamic>>(
      '$_productsPath/search',
      query: {'q': query, 'limit': limit, 'skip': offset},
      cancel: cancel,
    );
    return ProductsPageModel.fromJson(json);
  }
}
