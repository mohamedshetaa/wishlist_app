import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/errors/exceptions.dart';
import '../models/product_model.dart';

/// Talks to the products API and nothing else.
///
/// Every failure leaves this class as a typed [AppException], so the
/// repository can translate it without inspecting strings or status codes.
class ProductRemoteDataSource {
  ProductRemoteDataSource({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;

  static const String productsUrl = 'https://dummyjson.com/products?limit=20';

  static const Duration _timeout = Duration(seconds: 10);

  /// Fetches the first 20 products.
  ///
  /// Throws [RequestTimeoutException], [NetworkException],
  /// [ServerException], [BadResponseException] or [ParseException].
  Future<List<ProductModel>> fetchProducts() async {
    final http.Response response = await _get(Uri.parse(productsUrl));

    if (response.statusCode != 200) {
      throw ServerException(response.statusCode);
    }

    Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const ParseException('Response body is not valid JSON');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const BadResponseException('Response body is not a JSON object');
    }

    final Object? rawProducts = decoded['products'];
    if (rawProducts is! List) {
      throw const BadResponseException('Response has no "products" list');
    }

    final List<ProductModel> products = <ProductModel>[];
    for (final Object? item in rawProducts) {
      // One malformed item is skipped instead of failing the whole list.
      if (item is Map<String, dynamic>) {
        products.add(ProductModel.fromJson(item));
      }
    }
    return products;
  }

  /// Performs the GET and turns every transport problem into an exception
  /// the rest of the app understands.
  Future<http.Response> _get(Uri uri) async {
    try {
      return await _client.get(uri).timeout(_timeout);
    } on TimeoutException {
      throw const RequestTimeoutException();
    } on http.ClientException catch (error) {
      throw NetworkException(
        error.message.isEmpty ? 'No internet connection' : error.message,
      );
    } on Exception catch (_) {
      throw const NetworkException();
    }
  }
}
