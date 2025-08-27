part of 'product_bloc.dart';

enum ProductStatus { initial, loading, loadingMore, success, failure }

class ProductState extends Equatable {
  final ProductStatus status;
  final List<Product> products;
  final bool hasReachedMax;
  final String? errorMessage;
  final String? nextCursor;

  const ProductState({
    this.status = ProductStatus.initial,
    this.products = const [],
    this.hasReachedMax = false,
    this.errorMessage,
    this.nextCursor,
  });

  ProductState copyWith({
    ProductStatus? status,
    List<Product>? products,
    bool? hasReachedMax,
    String? errorMessage,
    String? nextCursor,
  }) {
    return ProductState(
      status: status ?? this.status,
      products: products ?? this.products,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      errorMessage: errorMessage ?? this.errorMessage,
      nextCursor: nextCursor ?? this.nextCursor,
    );
  }

  @override
  List<Object?> get props => [
        status,
        products,
        hasReachedMax,
        errorMessage,
        nextCursor,
      ];
}