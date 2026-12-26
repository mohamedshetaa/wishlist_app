import 'package:flutter/material.dart';

import '../../domain/entities/product.dart';

/// One row of the list: image, title, price, rating and the heart button.
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.isInWishlist,
    required this.onToggleWishlist,
  });

  final Product product;
  final bool isInWishlist;
  final VoidCallback onToggleWishlist;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String title =
        product.title.isEmpty ? 'منتج بدون اسم' : product.title;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            _Thumbnail(url: product.thumbnail),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Text(
                        '\$${product.price.toStringAsFixed(2)}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(
                        Icons.star_rounded,
                        size: 18,
                        color: Colors.amber,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        product.rating.toStringAsFixed(1),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onToggleWishlist,
              tooltip: isInWishlist ? 'شيل من المفضلة' : 'ضيف للمفضلة',
              icon: Icon(
                isInWishlist ? Icons.favorite : Icons.favorite_border,
                color: isInWishlist ? Colors.redAccent : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The product image, with a placeholder for a missing or broken URL.
class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.url});

  final String url;

  static const double _size = 84;

  @override
  Widget build(BuildContext context) {
    final Widget child = url.isEmpty
        ? _placeholder()
        : Image.network(
            url,
            width: _size,
            height: _size,
            fit: BoxFit.contain,
            errorBuilder: (BuildContext context, Object error, StackTrace? stack) {
              return _placeholder();
            },
          );

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(width: _size, height: _size, child: child),
    );
  }

  Widget _placeholder() {
    return Container(
      width: _size,
      height: _size,
      color: Colors.grey.shade200,
      child: const Icon(
        Icons.image_not_supported_outlined,
        color: Colors.grey,
      ),
    );
  }
}
