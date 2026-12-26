import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/wishlist_repository.dart';
import '../datasources/product_remote_data_source.dart';
import '../models/product_model.dart';

/// Turns API models into domain entities and technical errors into [Failure]s.
///
/// This is the only place in the app that knows both worlds, which is why the
/// mapping lives here and nowhere else.
class WishlistRepositoryImpl implements WishlistRepository {
  const WishlistRepositoryImpl(this._remoteDataSource);

  final ProductRemoteDataSource _remoteDataSource;

  @override
  Future<List<Product>> getProducts() async {
    try {
      final List<ProductModel> models = await _remoteDataSource.fetchProducts();
      // Upcast to the domain type so the UI cannot touch model-only details.
      return List<Product>.unmodifiable(models);
    } on AppException catch (error) {
      throw Failure(error.message, error.type);
    } catch (error) {
      throw Failure('Unexpected error: $error', FailureType.unknown);
    }
  }
}
