import '../models/product.dart';

sealed class ProductsState {
  const ProductsState();
}

final class ProductsLoading extends ProductsState {
  const ProductsLoading();
}

final class ProductsError extends ProductsState {
  const ProductsError(this.message);
  final String message;
}

final class ProductsLoaded extends ProductsState {
  const ProductsLoaded(
    this.products, {
    required this.total,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<Product> products;
  final int total;

  /// True while the next page is on its way. The list stays on screen and a
  /// second "Load more" tap is ignored.
  final bool isLoadingMore;

  /// Set when loading the next page failed. The pages already shown stay.
  final String? loadMoreError;

  bool get hasMore => products.length < total;
}
