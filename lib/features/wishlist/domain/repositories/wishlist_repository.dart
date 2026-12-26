import '../entities/product.dart';

/// The contract the presentation layer depends on.
///
/// The domain does not care whether the products come from HTTP, a database or
/// a fake. Implementations must throw a `Failure` when something goes wrong.
abstract class WishlistRepository {
  Future<List<Product>> getProducts();
}
