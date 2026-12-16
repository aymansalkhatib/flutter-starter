import 'package:flutter_starter/core/di/service_locator.dart';
import 'package:flutter_starter/features/products/data/datasources/products_local_data_source.dart';
import 'package:flutter_starter/features/products/data/datasources/products_remote_data_source.dart';
import 'package:flutter_starter/features/products/data/repositories/products_repository_impl.dart';
import 'package:flutter_starter/features/products/domain/repositories/products_repository.dart';
import 'package:flutter_starter/features/products/domain/usecases/get_product_use_case.dart';
import 'package:flutter_starter/features/products/domain/usecases/get_products_use_case.dart';
import 'package:flutter_starter/features/products/domain/usecases/search_products_use_case.dart';
import 'package:flutter_starter/features/products/presentation/product_details/cubit/product_details_cubit.dart';
import 'package:flutter_starter/features/products/presentation/products/cubit/products_cubit.dart';
import 'package:flutter_starter/features/products/presentation/products_search/cubit/products_search_cubit.dart';

/// Called once by `configureDependencies` (lib/app/di/injection.dart).
void registerProductsDependencies() {
  // Data
  sl.registerLazySingleton<ProductsRemoteDataSource>(
    () => ProductsRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<ProductsLocalDataSource>(
    () => ProductsLocalDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<ProductsRepository>(
    () => ProductsRepositoryImpl(remote: sl(), local: sl()),
  );

  // Domain
  sl.registerLazySingleton<GetProductsUseCase>(() => GetProductsUseCase(sl()));
  sl.registerLazySingleton<GetProductUseCase>(() => GetProductUseCase(sl()));
  sl.registerLazySingleton<SearchProductsUseCase>(
    () => SearchProductsUseCase(sl()),
  );

  // Presentation
  sl.registerFactory<ProductsCubit>(() => ProductsCubit(getProducts: sl()));
  sl.registerFactory<ProductsSearchCubit>(
    () => ProductsSearchCubit(searchProducts: sl()),
  );
  sl.registerFactoryParam<ProductDetailsCubit, int, void>(
    (productId, _) =>
        ProductDetailsCubit(productId: productId, getProduct: sl()),
  );
}
