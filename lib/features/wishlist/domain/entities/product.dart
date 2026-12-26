/// A product as the app understands it, independent of any API.
///
/// Nothing in this file knows that the data comes from dummyjson.com.
class Product {
  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.thumbnail,
    required this.rating,
  });

  final int id;
  final String title;
  final double price;

  /// Image URL. May be empty when the API does not provide one.
  final String thumbnail;

  /// Rating out of 5. Zero when the API does not provide one.
  final double rating;
}
