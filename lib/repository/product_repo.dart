

import '../services/shopify_service.dart';
import '../utils/constant.dart';

class ProductRepository {
  final ShopifyService _shopifyService;

  ProductRepository()
      : _shopifyService = ShopifyService(
          accessToken: Constants.storefrontAccessToken,
        );

  Future<ProductsResponse> getProducts({int first = 10, String? after}) async {
    return await _shopifyService.getProducts(first: first, after: after);
  }
}