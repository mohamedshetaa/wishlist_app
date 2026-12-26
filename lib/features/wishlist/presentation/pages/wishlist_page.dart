import 'package:flutter/material.dart';

import '../../domain/entities/product.dart';
import '../../domain/usecases/get_products.dart';
import '../controllers/wishlist_controller.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/product_card.dart';

/// The wishlist screen.
///
/// It owns the controller (so it can dispose it) and only reads state from it.
class WishlistPage extends StatefulWidget {
  const WishlistPage({super.key, required this.getProducts});

  final GetProducts getProducts;

  @override
  State<WishlistPage> createState() => _WishlistPageState();
}

class _WishlistPageState extends State<WishlistPage> {
  late final WishlistController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WishlistController(getProducts: widget.getProducts);
    _controller.loadProducts();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (BuildContext context, Widget? child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('المنتجات'),
            actions: <Widget>[
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 16),
                child: Row(
                  children: <Widget>[
                    const Icon(Icons.favorite, color: Colors.redAccent),
                    const SizedBox(width: 4),
                    Text(
                      '${_controller.wishlistCount}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
          body: Column(
            children: <Widget>[
              _FilterBar(
                value: _controller.showWishlistOnly,
                onChanged: _controller.setShowWishlistOnly,
              ),
              Expanded(child: _buildBody()),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody() {
    switch (_controller.status) {
      case WishlistStatus.initial:
      case WishlistStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case WishlistStatus.error:
        return ErrorView(
          failure: _controller.failure,
          onRetry: _controller.loadProducts,
        );
      case WishlistStatus.loaded:
        return _buildList();
    }
  }

  Widget _buildList() {
    final List<Product> products = _controller.visibleProducts;

    if (products.isEmpty) {
      return EmptyView(
        message: _controller.showWishlistOnly
            ? 'مفيش حاجة في المفضلة لسه.\nدوس على القلب في أي منتج.'
            : 'مفيش منتجات متاحة دلوقتي.',
        icon: _controller.showWishlistOnly
            ? Icons.favorite_border
            : Icons.inbox_outlined,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 4, bottom: 16),
      itemCount: products.length,
      itemBuilder: (BuildContext context, int index) {
        final Product product = products[index];
        return ProductCard(
          product: product,
          isInWishlist: _controller.isInWishlist(product),
          onToggleWishlist: () => _controller.toggleWishlist(product),
        );
      },
    );
  }
}

/// The "wishlist only" switch above the list.
class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 0),
      child: Row(
        children: <Widget>[
          const Expanded(
            child: Text(
              'اعرض المفضلة بس',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
