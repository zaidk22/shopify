import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/bloc/product_bloc.dart';
import 'widgets/loading_indicator.dart';
import 'widgets/product_item.dart';

class ProductList extends StatefulWidget {
  const ProductList({super.key});

  @override
  State<ProductList> createState() => _ProductListState();
}

class _ProductListState extends State<ProductList> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);


    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductBloc>().add(const LoadProductsEvent());
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    final threshold = maxScroll * 0.8;

    if (currentScroll >= threshold) {

      _loadMoreProducts();
    }
  }

  void _loadMoreProducts() {
    final state = context.read<ProductBloc>().state;
    if (state.status != ProductStatus.loadingMore &&
        state.status != ProductStatus.loading &&
        !state.hasReachedMax) {
      context.read<ProductBloc>().add(const LoadProductsEvent(loadMore: true));
    }
  }

  Future<void> _refreshProducts() async {
    context.read<ProductBloc>().add(RefreshProductsEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Shopify"),
      ),
      body: BlocConsumer<ProductBloc, ProductState>(
        listener: (context, state) {
       
        },
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: _refreshProducts,
            child: CustomScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
           
                if (state.products.isNotEmpty)
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return ProductItem(product: state.products[index]);
                      },
                      childCount: state.products.length,
                    ),
                  ),

               
                if (state.status == ProductStatus.initial ||
                    (state.status == ProductStatus.loading &&
                        state.products.isEmpty))
                  const SliverFillRemaining(
                    child: LoadingIndicator(message: 'Loading products...'),
                  ),

            
                if (state.status == ProductStatus.loadingMore &&
                    state.products.isNotEmpty)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Center(
                        child: LoadingIndicator(
                            message: 'Loading more products...'),
                      ),
                    ),
                  ),

          
                if (state.hasReachedMax && state.products.isNotEmpty)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Center(
                        child: Text(
                          'No more products to load',
                          style: TextStyle(
                            color: Colors.grey,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ),
                  ),

             
                if (state.status == ProductStatus.failure &&
                    state.products.isEmpty)
                  SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Error: ${state.errorMessage}',
                            style: const TextStyle(color: Colors.red),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _refreshProducts,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  ),

          
                if (state.status == ProductStatus.success &&
                    state.products.isEmpty)
                  const SliverFillRemaining(
                    child: Center(
                      child: Text('No products found'),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
