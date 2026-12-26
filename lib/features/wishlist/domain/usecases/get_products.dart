import '../entities/product.dart';
import '../repositories/wishlist_repository.dart';

/// One use case: load the products shown on the wishlist screen.
///
/// Keeping this as a class means the presentation layer never talks to a
/// repository directly, and new rules (caching, filtering, sorting) get one
/// obvious home.
class GetProducts {
  const GetProducts(this._repository);

  final WishlistRepository _repository;

  Future<List<Product>> call() => _repository.getProducts();
}
