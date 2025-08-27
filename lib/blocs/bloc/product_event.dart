part of 'product_bloc.dart';



abstract class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object> get props => [];
}

class LoadProductsEvent extends ProductEvent {
  final bool loadMore;

  const LoadProductsEvent({this.loadMore = false});

  @override
  List<Object> get props => [loadMore];
}

class RefreshProductsEvent extends ProductEvent {}