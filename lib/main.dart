import 'package:flutter/material.dart';

import 'features/wishlist/data/datasources/product_remote_data_source.dart';
import 'features/wishlist/data/repositories/wishlist_repository_impl.dart';
import 'features/wishlist/domain/repositories/wishlist_repository.dart';
import 'features/wishlist/domain/usecases/get_products.dart';
import 'features/wishlist/presentation/pages/wishlist_page.dart';

void main() {
  // Composition root: the only place that wires the layers together.
  final ProductRemoteDataSource remoteDataSource = ProductRemoteDataSource();
  final WishlistRepository repository = WishlistRepositoryImpl(remoteDataSource);
  final GetProducts getProducts = GetProducts(repository);

  runApp(WishlistApp(getProducts: getProducts));
}

class WishlistApp extends StatelessWidget {
  const WishlistApp({super.key, required this.getProducts});

  final GetProducts getProducts;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wishlist',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6750A4)),
      ),
      // Arabic UI, so the whole app reads right to left.
      builder: (BuildContext context, Widget? child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: WishlistPage(getProducts: getProducts),
    );
  }
}
