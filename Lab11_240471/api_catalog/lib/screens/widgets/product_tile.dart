import 'package:flutter/material.dart';

import '../../models/product.dart';

/// One row of the list: thumbnail on the left, title and below it the price
/// (two decimals) and the rating (one decimal). Also reused by search.
class ProductTile extends StatelessWidget {
  const ProductTile(this.product, {super.key, this.onTap});

  final Product product;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Thumbnail(product.thumbnail, size: 56),
      title: Text(product.title, style: text.titleSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '\$${product.price.toStringAsFixed(2)} · ★ ${product.rating.toStringAsFixed(1)}',
      ),
    );
  }
}

/// A network image that shows an icon instead of a red error box when it
/// cannot be loaded, and a light placeholder while it loads.
class Thumbnail extends StatelessWidget {
  const Thumbnail(this.url, {super.key, required this.size, this.fit = BoxFit.cover});

  final String url;
  final double size;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: Center(child: Icon(Icons.image_not_supported_outlined, color: scheme.onSurfaceVariant)),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox.square(
        dimension: size,
        child: Image.network(
          url,
          fit: fit,
          errorBuilder: (_, _, _) => placeholder,
          loadingBuilder: (context, child, progress) =>
              progress == null ? child : ColoredBox(color: scheme.surfaceContainerHighest),
        ),
      ),
    );
  }
}
