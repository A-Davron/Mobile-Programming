import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/details_cubit.dart';
import '../data/product_api.dart';
import '../models/product.dart';
import '../models/review.dart';
import 'widgets/message_view.dart';
import 'widgets/product_tile.dart';
import 'widgets/stars.dart';

/// Creates its own DetailsCubit for [productId]; BlocProvider closes it when
/// the screen is popped.
class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key, required this.productId, required this.title});

  final int productId;
  final String title;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => DetailsCubit(c.read<ProductApi>(), productId)..load(),
      child: Scaffold(
        appBar: AppBar(title: Text(title, overflow: TextOverflow.ellipsis)),
        body: BlocBuilder<DetailsCubit, DetailsState>(
          builder: (context, state) => switch (state) {
            DetailsLoading() => const Center(child: CircularProgressIndicator()),
            DetailsError(:final message) => MessageView(
                icon: Icons.cloud_off,
                message: message,
                actionLabel: 'Retry',
                onAction: () => context.read<DetailsCubit>().load(),
              ),
            DetailsLoaded(:final product) => _Details(product: product),
          },
        ),
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final images = product.images.isEmpty ? [product.thumbnail] : product.images;
    final d = product.dimensions;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        SizedBox(
          height: 260,
          child: PageView(
            children: [
              for (final url in images)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Thumbnail(url, size: 260, fit: BoxFit.contain),
                ),
            ],
          ),
        ),
        if (images.length > 1)
          Center(
            child: Text('${images.length} images · swipe', style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(product.title, style: text.headlineSmall),
              if (product.brand != null) Text(product.brand!, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text('\$${product.price.toStringAsFixed(2)}', style: text.titleLarge),
                  const SizedBox(width: 12),
                  Stars(product.rating),
                  const SizedBox(width: 4),
                  Text(product.rating.toStringAsFixed(1)),
                ],
              ),
              const SizedBox(height: 16),
              Text(product.description, style: text.bodyMedium),
              const SizedBox(height: 16),
              Text('Dimensions', style: text.titleMedium),
              const SizedBox(height: 4),
              Text(
                '${d.width.toStringAsFixed(2)} × ${d.height.toStringAsFixed(2)} × ${d.depth.toStringAsFixed(2)} cm '
                '(width × height × depth)',
              ),
              const SizedBox(height: 24),
              Text('Reviews (${product.reviews.length})', style: text.titleMedium),
            ],
          ),
        ),
        if (product.reviews.isEmpty)
          const Padding(padding: EdgeInsets.all(16), child: Text('No reviews yet.'))
        else
          for (final review in product.reviews) _ReviewTile(review: review),
      ],
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});

  final Review review;

  String _date(DateTime d) {
    final local = d.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)}';
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Stars(review.rating.toDouble(), size: 14),
              const SizedBox(width: 8),
              Expanded(child: Text(review.reviewerName, style: text.titleSmall, overflow: TextOverflow.ellipsis)),
              Text(_date(review.date), style: text.bodySmall),
            ],
          ),
          const SizedBox(height: 4),
          Text(review.comment),
          const Divider(height: 24),
        ],
      ),
    );
  }
}
