import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/products_cubit.dart';
import 'details_screen.dart';
import 'search_screen.dart';
import 'widgets/message_view.dart';
import 'widgets/product_tile.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            tooltip: 'Search',
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SearchScreen()),
            ),
          ),
        ],
      ),
      body: BlocConsumer<ProductsCubit, ProductsState>(
        listenWhen: (_, state) => state is ProductsLoaded && state.loadMoreError != null,
        listener: (context, state) => ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text((state as ProductsLoaded).loadMoreError!)),
        ),
        builder: (context, state) => switch (state) {
          ProductsLoading() => const Center(child: CircularProgressIndicator()),
          ProductsError(:final message) => MessageView(
              icon: Icons.cloud_off,
              message: message,
              actionLabel: 'Retry',
              onAction: () => context.read<ProductsCubit>().load(),
            ),
          ProductsLoaded() => _ProductList(state: state),
        },
      ),
    );
  }
}

class _ProductList extends StatelessWidget {
  const _ProductList({required this.state});

  final ProductsLoaded state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductsCubit>();
    final products = state.products;

    return RefreshIndicator(
      onRefresh: cubit.refresh,
      child: ListView.separated(
        // Always scrollable, so pull-to-refresh works even on a short list.
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: products.length + (state.hasMore ? 1 : 0),
        separatorBuilder: (_, _) => const Divider(height: 1, indent: 88),
        itemBuilder: (context, i) {
          if (i == products.length) return _LoadMoreButton(state: state);
          final product = products[i];
          return ProductTile(
            product,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => DetailsScreen(productId: product.id, title: product.title)),
            ),
          );
        },
      ),
    );
  }
}

class _LoadMoreButton extends StatelessWidget {
  const _LoadMoreButton({required this.state});

  final ProductsLoaded state;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: OutlinedButton(
        onPressed: state.isLoadingMore ? null : () => context.read<ProductsCubit>().loadMore(),
        child: state.isLoadingMore
            ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : Text('Load more (${state.products.length} of ${state.total})'),
      ),
    );
  }
}
