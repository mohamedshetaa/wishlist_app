import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wishlist_app/core/errors/failures.dart';
import 'package:wishlist_app/features/wishlist/domain/entities/product.dart';
import 'package:wishlist_app/features/wishlist/domain/repositories/wishlist_repository.dart';
import 'package:wishlist_app/features/wishlist/domain/usecases/get_products.dart';
import 'package:wishlist_app/features/wishlist/presentation/pages/wishlist_page.dart';
import 'package:wishlist_app/features/wishlist/presentation/widgets/product_card.dart';

/// A repository that never touches the network, so the page can be tested.
class _FakeRepository implements WishlistRepository {
  _FakeRepository({this.failure});

  final Failure? failure;

  @override
  Future<List<Product>> getProducts() async {
    final Failure? error = failure;
    if (error != null) {
      throw error;
    }
    return List<Product>.generate(
      20,
      (int index) => Product(
        id: index + 1,
        title: 'Product ${index + 1}',
        price: (10 + index).toDouble(),
        thumbnail: '',
        rating: 4.2,
      ),
    );
  }
}

Widget _app(WishlistRepository repository) {
  return MaterialApp(
    builder: (BuildContext context, Widget? child) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      );
    },
    home: WishlistPage(getProducts: GetProducts(repository)),
  );
}

void main() {
  testWidgets('shows the products after loading', (WidgetTester tester) async {
    await tester.pumpWidget(_app(_FakeRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Product 1'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border), findsWidgets);
  });

  testWidgets('adds a product to the wishlist and filters the list',
      (WidgetTester tester) async {
    await tester.pumpWidget(_app(_FakeRepository()));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.favorite_border).first);
    await tester.pumpAndSettle();

    // The card's heart is filled and the app bar badge shows 1.
    expect(
      find.descendant(
        of: find.byType(ProductCard).first,
        matching: find.byIcon(Icons.favorite),
      ),
      findsOneWidget,
    );
    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(find.text('Product 1'), findsOneWidget);
    expect(find.text('Product 2'), findsNothing);
  });

  testWidgets('shows the error message and a retry button',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _app(_FakeRepository(failure: const Failure('offline', FailureType.network))),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('مفيش اتصال بالإنترنت. اتأكد من الشبكة وحاول تاني.'),
      findsOneWidget,
    );
    expect(find.text('حاول تاني'), findsOneWidget);
  });

  testWidgets('shows the empty wishlist state', (WidgetTester tester) async {
    await tester.pumpWidget(_app(_FakeRepository()));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(find.text('مفيش حاجة في المفضلة لسه.\nدوس على القلب في أي منتج.'),
        findsOneWidget);
  });
}
