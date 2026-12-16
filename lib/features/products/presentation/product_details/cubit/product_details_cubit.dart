import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/bloc/safe_emit.dart';
import 'package:flutter_starter/core/bloc/view_status.dart';
import 'package:flutter_starter/core/domain/result.dart';
import 'package:flutter_starter/features/products/domain/usecases/get_product_use_case.dart';
import 'package:flutter_starter/features/products/presentation/product_details/cubit/product_details_state.dart';

/// Loads one product. Created per screen with its id:
/// `sl<ProductDetailsCubit>(param1: productId)`.
class ProductDetailsCubit extends Cubit<ProductDetailsState> {
  ProductDetailsCubit({required this._productId, required this._getProduct})
    : super(const ProductDetailsState());

  final int _productId;
  final GetProductUseCase _getProduct;

  /// First load and retry.
  Future<void> load() async {
    if (state.status.isLoading) return;
    safeEmit(state.copyWith(status: ViewStatus.loading, failure: null));
    final result = await _getProduct(GetProductParams(id: _productId));
    switch (result) {
      case Ok(:final value):
        safeEmit(state.copyWith(status: ViewStatus.success, product: value));
      case Err(:final failure):
        safeEmit(state.copyWith(status: ViewStatus.failure, failure: failure));
    }
  }
}
