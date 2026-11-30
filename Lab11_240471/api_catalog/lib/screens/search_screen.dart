import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/search_bloc.dart';
import '../data/product_api.dart';
import 'details_screen.dart';
import 'widgets/message_view.dart';
import 'widgets/product_tile.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => SearchBloc(c.read<ProductApi>()),
      child: const _SearchView(),
    );
  }
}

class _SearchView extends StatefulWidget {
  const _SearchView();

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => context.read<SearchBloc>().add(SearchSubmitted(_controller.text));

  void _clear() {
    _controller.clear();
    context.read<SearchBloc>().add(const SearchCleared());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            hintText: 'Search products',
            border: InputBorder.none,
            suffixIcon: ListenableBuilder(
              listenable: _controller,
              builder: (context, _) => _controller.text.isEmpty
                  ? const SizedBox.shrink()
                  : IconButton(tooltip: 'Clear', icon: const Icon(Icons.clear), onPressed: _clear),
            ),
          ),
        ),
        actions: [IconButton(tooltip: 'Search', icon: const Icon(Icons.search), onPressed: _submit)],
      ),
      body: BlocBuilder<SearchBloc, SearchState>(
        builder: (context, state) => switch (state) {
          SearchIdle() => const MessageView(
              icon: Icons.manage_search,
              message: 'Type a product name, for example "phone", and press search.',
            ),
          SearchLoading() => const Center(child: CircularProgressIndicator()),
          SearchResults(:final products) => ListView.separated(
              itemCount: products.length,
              separatorBuilder: (_, _) => const Divider(height: 1, indent: 88),
              itemBuilder: (context, i) => ProductTile(
                products[i],
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => DetailsScreen(productId: products[i].id, title: products[i].title),
                  ),
                ),
              ),
            ),
          SearchEmpty(:final query) => MessageView(
              icon: Icons.search_off,
              message: 'No products match "$query". Try a shorter or different word.',
            ),
          SearchError(:final message) => MessageView(
              icon: Icons.cloud_off,
              message: message,
              actionLabel: 'Retry',
              onAction: _submit,
            ),
        },
      ),
    );
  }
}
