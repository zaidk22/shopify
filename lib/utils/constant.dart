class Constants {
  static const String storefrontAccessToken = 'd2c471e3b040cda6c07f5a6e5f558541';
  static const String shopifyStoreUrl = 'https://stikky-dev-assessment.myshopify.com';
  static const String graphQLEndpoint = '$shopifyStoreUrl/api/2023-10/graphql.json';
  static const int pageSize = 10;
    static String getProductShareUrl(String handle) {
    return '$shopifyStoreUrl/products/$handle';
  }
}