# Wishlist App

A small Flutter app: a products list loaded from a real API, with an in-memory
wishlist, a "wishlist only" filter, and visible error handling.

## Run

```bash
# generates android/ and ios/ for your installed Flutter version
flutter create .

# flutter create adds the template counter test, this project does not use it
rm -f test/widget_test.dart

flutter pub get
flutter run
```

Requires Flutter 3.10+ (Dart 3). The only dependency is `http`.

Tests (2 parser tests, 4 widget tests with a fake repository, no network):

```bash
flutter test
```

`GUIDE_AR.md` is the Arabic run-and-record guide.

## API

`GET https://dummyjson.com/products?limit=20` - no key needed. Each product
gives `id`, `title`, `price`, `thumbnail` and `rating`. Parsing is defensive:
a missing, null or wrongly typed field becomes a default value, and a single
malformed item is skipped instead of breaking the whole list.

## Architecture

- `lib/core/errors/` - `exceptions.dart` (technical errors, data layer) and
  `failures.dart` (the user-safe `Failure` that crosses layers).
- `lib/features/wishlist/domain/` - `Product` entity, the abstract
  `WishlistRepository` contract, and the `GetProducts` use case. No Flutter,
  no `http`, no JSON here.
- `lib/features/wishlist/data/` - `ProductModel` (JSON to entity),
  `ProductRemoteDataSource` (the only class that calls `http`) and
  `WishlistRepositoryImpl`, which converts models to entities and exceptions
  to failures.
- `lib/features/wishlist/presentation/` - `WishlistController` (a
  `ChangeNotifier` with `initial/loading/loaded/error`), the page, and the
  card, error and empty widgets.
- `lib/main.dart` - the composition root that wires the layers together.

Dependencies point inwards only: presentation to domain, data to domain,
domain to nothing. `main.dart` is the single place that knows every layer.

## Error handling

1. `ProductRemoteDataSource.fetchProducts()` throws a typed exception:
   `RequestTimeoutException`, `NetworkException`, `ServerException`,
   `BadResponseException` or `ParseException`.
2. `WishlistRepositoryImpl` catches `AppException` and throws a `Failure`
   carrying the same `FailureType`; anything unexpected becomes
   `FailureType.unknown`.
3. `WishlistController.loadProducts()` catches `Failure` and moves the state to
   `WishlistStatus.error`.
4. `ErrorView` maps the `FailureType` to an Arabic message and offers a retry
   button that calls `loadProducts()` again.

Loading, error, empty-list and empty-wishlist states each have their own UI.
