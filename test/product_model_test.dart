import 'package:flutter_test/flutter_test.dart';
import 'package:wishlist_app/features/wishlist/data/models/product_model.dart';

void main() {
  test('parses a well formed product', () {
    final ProductModel model = ProductModel.fromJson(<String, dynamic>{
      'id': 1,
      'title': 'Phone',
      'price': 99.5,
      'thumbnail': 'https://example.com/a.png',
      'rating': 4.2,
    });

    expect(model.id, 1);
    expect(model.title, 'Phone');
    expect(model.price, 99.5);
    expect(model.rating, 4.2);
  });

  test('survives missing and wrongly typed fields', () {
    final ProductModel model = ProductModel.fromJson(<String, dynamic>{
      'id': '7',
      'price': '12.5',
      'title': null,
    });

    expect(model.id, 7);
    expect(model.price, 12.5);
    expect(model.title, '');
    expect(model.thumbnail, '');
    expect(model.rating, 0);
  });
}
