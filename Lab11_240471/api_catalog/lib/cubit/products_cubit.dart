import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/product_api.dart';
import 'products_state.dart';

export 'products_state.dart';

class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit(this._api) : super(const ProductsLoading());

  final ProductApi _api;

  /// First page, with the full-screen spinner. Also used by Retry.
  Future<void> load() async {
    emit(const ProductsLoading());
    await _loadFirstPage();
  }

  /// Pull to refresh: reloads the first page but keeps the current list on
  /// screen under the RefreshIndicator until the new page arrives.
  Future<void> refresh() => _loadFirstPage();

  Future<void> _loadFirstPage() async {
    try {
      final page = await _api.getProducts();
      if (isClosed) return; // the user left the screen mid-request
      emit(ProductsLoaded(page.products, total: page.total));
    } on ApiException catch (e) {
      if (!isClosed) emit(ProductsError(e.message));
    }
  }

  /// Next page, appended to the products already shown.
  Future<void> loadMore() async {
    final current = state;
    // Only from a loaded list, only if there is more, and never twice at once:
    // the flag is emitted synchronously, so a second tap sees it and returns.
    if (current is! ProductsLoaded || !current.hasMore || current.isLoadingMore) return;

    emit(ProductsLoaded(current.products, total: current.total, isLoadingMore: true));
    try {
      final page = await _api.getProducts(skip: current.products.length);
      if (isClosed) return;
      emit(ProductsLoaded([...current.products, ...page.products], total: page.total));
    } on ApiException catch (e) {
      if (!isClosed) {
        emit(ProductsLoaded(current.products, total: current.total, loadMoreError: e.message));
      }
    }
  }
}
