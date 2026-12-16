import 'package:flutter_starter/core/storage/cache_store.dart';
import 'package:flutter_starter/features/products/data/models/products_page_model.dart';

abstract interface class ProductsLocalDataSource {
  /// The first page as last fetched, or `null` when nothing was saved yet.
  ProductsPageModel? readFirstPage();

  Future<void> saveFirstPage(ProductsPageModel page);
}

class ProductsLocalDataSourceImpl implements ProductsLocalDataSource {
  const ProductsLocalDataSourceImpl(this._cache);

  final CacheStore _cache;

  /// Bump the version when the model's JSON shape changes.
  static const String _firstPageKey = 'products.first_page.v2';

  @override
  ProductsPageModel? readFirstPage() {
    final json = _cache.readJson(_firstPageKey);
    return json == null ? null : ProductsPageModel.fromJson(json);
  }

  @override
  Future<void> saveFirstPage(ProductsPageModel page) =>
      _cache.writeJson(_firstPageKey, page.toJson());
}
