import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/product_model.dart';
import '../../repository/product_repo.dart';
import '../../utils/constant.dart';
part 'product_event.dart';
part 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductRepository _productRepository;

  ProductBloc({required ProductRepository productRepository})
      : _productRepository = productRepository,
        super(const ProductState()) {
    on<LoadProductsEvent>(_onLoadProducts);
    on<RefreshProductsEvent>(_onRefreshProducts);
  }

  Future<void> _onLoadProducts(
    LoadProductsEvent event,
    Emitter<ProductState> emit,
  ) async {
    if (event.loadMore) {
      if (state.hasReachedMax || state.status == ProductStatus.loadingMore) return;
      if (state.nextCursor == null) return; 
      emit(state.copyWith(status: ProductStatus.loadingMore));
    } else {
      if (state.status == ProductStatus.loading) return;
      emit(state.copyWith(
        status: ProductStatus.loading,
        errorMessage: null,
      ));
    }

    try {
      final response = await _productRepository.getProducts(
        first: Constants.pageSize,
        after: event.loadMore ? state.nextCursor : null,
      );

      final hasReachedMax = !response.hasNextPage;

      emit(state.copyWith(
        status: ProductStatus.success,
        products: event.loadMore
            ? [...state.products, ...response.products]
            : response.products,
        hasReachedMax: hasReachedMax,
        nextCursor: response.nextCursor, 
      ));
    } catch (error) {
      print('ProductBloc Error: $error');
      emit(state.copyWith(
        status: ProductStatus.failure,
        errorMessage: error.toString(),
      ));
    }
  }

  Future<void> _onRefreshProducts(
    RefreshProductsEvent event,
    Emitter<ProductState> emit,
  ) async {
    emit(const ProductState());
    add(const LoadProductsEvent());
  }
}