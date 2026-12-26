import 'package:flutter/foundation.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/get_products.dart';

/// The four states the screen can be in. Exactly one is active at a time.
enum WishlistStatus { initial, loading, loaded, error }

/// Holds the screen state and the in-memory wishlist.
///
/// A plain [ChangeNotifier] keeps the project dependency free: the page listens
/// with a `ListenableBuilder`, and nothing outside this file mutates the state.
class WishlistController extends ChangeNotifier {
  WishlistController({required GetProducts getProducts})
      : _getProducts = getProducts;

  final GetProducts _getProducts;

  WishlistStatus _status = WishlistStatus.initial;
  List<Product> _products = const <Product>[];
  final Set<int> _wishlistIds = <int>{};
  Failure? _failure;
  bool _showWishlistOnly = false;
  bool _isDisposed = false;

  WishlistStatus get status => _status;

  Failure? get failure => _failure;

  bool get showWishlistOnly => _showWishlistOnly;

  int get wishlistCount => _wishlistIds.length;

  /// What the list should render: all products, or only the saved ones.
  List<Product> get visibleProducts {
    if (!_showWishlistOnly) {
      return _products;
    }
    return List<Product>.unmodifiable(
      _products.where((Product product) => _wishlistIds.contains(product.id)),
    );
  }

  bool isInWishlist(Product product) => _wishlistIds.contains(product.id);

  /// Loads the products. Safe to call again from the retry button.
  Future<void> loadProducts() async {
    if (_status == WishlistStatus.loading) {
      return;
    }

    _status = WishlistStatus.loading;
    _failure = null;
    _notify();

    try {
      final List<Product> products = await _getProducts();
      _products = products;
      _status = WishlistStatus.loaded;
    } on Failure catch (failure) {
      _failure = failure;
      _status = WishlistStatus.error;
    } catch (_) {
      _failure = const Failure('Unexpected error', FailureType.unknown);
      _status = WishlistStatus.error;
    }

    _notify();
  }

  /// Adds or removes one product from the wishlist.
  void toggleWishlist(Product product) {
    if (!_wishlistIds.remove(product.id)) {
      _wishlistIds.add(product.id);
    }
    _notify();
  }

  /// Switches between "all products" and "wishlist only".
  void setShowWishlistOnly(bool value) {
    if (_showWishlistOnly == value) {
      return;
    }
    _showWishlistOnly = value;
    _notify();
  }

  void _notify() {
    if (_isDisposed) {
      return;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
