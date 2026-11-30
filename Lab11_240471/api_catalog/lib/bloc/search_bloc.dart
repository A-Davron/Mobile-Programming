import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/product_api.dart';
import 'search_event.dart';
import 'search_state.dart';

export 'search_event.dart';
export 'search_state.dart';

/// T15: set to `Duration(seconds: 3)` to make every search slow on purpose,
/// then search "phone" and immediately "laptop". Keep it null otherwise.
const Duration? t15SearchDelay = null;

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc(this._api, {this.searchDelay = t15SearchDelay}) : super(const SearchIdle()) {
    // restartable: a new SearchSubmitted cancels the handler that is still
    // waiting, and that old handler's late emit is ignored.
    on<SearchSubmitted>(_onSubmitted, transformer: restartable());
    on<SearchCleared>((event, emit) => emit(const SearchIdle()));
  }

  final ProductApi _api;
  final Duration? searchDelay;

  Future<void> _onSubmitted(SearchSubmitted event, Emitter<SearchState> emit) async {
    final query = event.query.trim();
    if (query.isEmpty) {
      emit(const SearchIdle());
      return;
    }

    emit(const SearchLoading());
    try {
      final page = await _api.search(query, delay: searchDelay);
      emit(page.products.isEmpty ? SearchEmpty(query) : SearchResults(page.products));
    } on ApiException catch (e) {
      emit(SearchError(e.message));
    }
  }
}
