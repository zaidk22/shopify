import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/product_model.dart';
import '../utils/constant.dart';

class ProductsResponse {
  final List<Product> products;
  final String? nextCursor;
  final bool hasNextPage;

  ProductsResponse({
    required this.products,
    this.nextCursor,
    required this.hasNextPage,
  });
}

class ShopifyService {
  final String accessToken;

  ShopifyService({required this.accessToken});

  Future<ProductsResponse> getProducts({int first = 10, String? after}) async {
    final query = '''
      query GetProducts(\$first: Int!, \$after: String) {
        products(first: \$first, after: \$after) {
          pageInfo {
            hasNextPage
            endCursor
          }
          edges {
            node {
              id
              title
              handle
              onlineStoreUrl
              images(first: 1) {
                edges {
                  node {
                    url
                  }
                }
              }
              variants(first: 1) {
                edges {
                  node {
                    price {
                      amount
                      currencyCode
                    }
                    compareAtPrice {
                      amount
                      currencyCode
                    }
                  }
                }
              }
            }
          }
        }
      }
    ''';

    final variables = {
      'first': first,
      'after': after,
    };

    try {
      final response = await http.post(
        Uri.parse(Constants.graphQLEndpoint),
        headers: {
          'Content-Type': 'application/json',
          'X-Shopify-Storefront-Access-Token': accessToken,
        },
        body: json.encode({
          'query': query,
          'variables': variables,
        }),
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        
   
        if (jsonResponse['errors'] != null) {
          final errors = jsonResponse['errors'];
          throw Exception('GraphQL Errors: ${errors.map((e) => e['message']).join(', ')}');
        }
        

        if (jsonResponse['data'] == null || jsonResponse['data']['products'] == null) {
          throw Exception('Invalid response format: missing products data');
        }

        final productsData = jsonResponse['data']['products'];
        final pageInfo = productsData['pageInfo'];
        final edges = productsData['edges'] as List;

        final products = edges.map<Product>((productData) {
          final node = productData['node'];
          final images = node['images']['edges'] as List;
          final variants = node['variants']['edges'] as List;

          return Product(
            id: node['id'] as String,
            title: node['title'] as String,
            handle: node['handle'] as String,
            onlineStoreUrl: node['onlineStoreUrl'] as String?,
            imageUrl: images.isNotEmpty ? images[0]['node']['url'] as String? : null,
            price: double.parse(variants[0]['node']['price']['amount'] as String),
            compareAtPrice: variants[0]['node']['compareAtPrice'] != null
                ? double.parse(variants[0]['node']['compareAtPrice']['amount'] as String)
                : null,
          );
        }).toList();

        return ProductsResponse(
          products: products,
          nextCursor: pageInfo['endCursor'],
          hasNextPage: pageInfo['hasNextPage'],
        );
      } else {
        throw Exception('HTTP Error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Shopify API Error: $e');
      rethrow;
    }
  }
}