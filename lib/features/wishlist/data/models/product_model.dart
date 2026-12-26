import '../../domain/entities/product.dart';

/// The API shape of a product.
///
/// It extends the domain entity, so the rest of the app only ever sees a
/// [Product]. Parsing is defensive on purpose: a missing, null or wrongly
/// typed field becomes a sane default instead of crashing the screen.
class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.title,
    required super.price,
    required super.thumbnail,
    required super.rating,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: _asInt(json['id']),
      title: _asString(json['title']),
      price: _asDouble(json['price']),
      thumbnail: _asString(json['thumbnail']),
      rating: _asDouble(json['rating']),
    );
  }

  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static double _asDouble(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  static String _asString(Object? value) {
    if (value is String) return value.trim();
    if (value == null) return '';
    return value.toString().trim();
  }
}
