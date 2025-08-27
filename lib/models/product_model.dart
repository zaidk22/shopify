import 'package:equatable/equatable.dart';

import '../utils/constant.dart';

class Product extends Equatable {
  final String id;
  final String title;
  final String? imageUrl;
  final double price;
  final double? compareAtPrice;
  final String handle;
  final String? onlineStoreUrl;

  const Product({
    required this.id,
    required this.title,
    this.imageUrl,
    required this.price,
    this.compareAtPrice,
    required this.handle,
    this.onlineStoreUrl,
  });


  String get productUrl => onlineStoreUrl ?? '${Constants.shopifyStoreUrl}/products/$handle';

  @override
  List<Object?> get props => [
        id, 
        title, 
        imageUrl, 
        price, 
        compareAtPrice, 
        handle, 
        onlineStoreUrl
      ];
}