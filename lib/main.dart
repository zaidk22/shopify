import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopify/presentations/product_screen.dart';

import 'blocs/bloc/product_bloc.dart';
import 'repository/product_repo.dart';


void main() {
  runApp(const MyApp());
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => ProductBloc(
            productRepository: ProductRepository(),
          )..add(const LoadProductsEvent()),
        ),
      ],
      child: MaterialApp(
        title: 'Stikky Shopify App',
        theme: ThemeData(
          primarySwatch: Colors.blue,
        ),
        debugShowCheckedModeBanner: false,
        home: ProductList(),
      ),
    );
  }
}