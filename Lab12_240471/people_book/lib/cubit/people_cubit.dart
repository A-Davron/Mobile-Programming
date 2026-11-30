import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/people_api.dart';
import '../models/person.dart';

sealed class PeopleState {
  const PeopleState();
}

final class PeopleLoading extends PeopleState {
  const PeopleLoading();
}

final class PeopleError extends PeopleState {
  const PeopleError(this.message);
  final String message;
}

final class PeopleLoaded extends PeopleState {
  const PeopleLoaded(
    this.people, {
    required this.seed,
    required this.page,
    this.loadingMore = false,
  });
  final List<Person> people;
  final String seed;
  final int page;
  final bool loadingMore;
}

class PeopleCubit extends Cubit<PeopleState> {
  PeopleCubit(this._api) : super(const PeopleLoading());
  final PeopleApi _api;

  /// The seed of the current list. Retry reuses it, refresh replaces it.
  String _seed = 'lab12';

  Future<void> load({String? seed}) async {
    _seed = seed ?? _seed;
    emit(const PeopleLoading());
    try {
      final page = await _api.getPeople(seed: _seed);
      if (isClosed) return;
      emit(PeopleLoaded(page.people, seed: page.seed, page: page.page));
    } on ApiException catch (e) {
      if (!isClosed) emit(PeopleError(e.message));
    }
  }

  /// Pull to refresh: a new seed means a new set of people.
  Future<void> refresh() =>
      load(seed: DateTime.now().millisecondsSinceEpoch.toString());

  Future<void> loadMore() async {
    final current = state;
    if (current is! PeopleLoaded || current.loadingMore) return;
    emit(
      PeopleLoaded(
        current.people,
        seed: current.seed,
        page: current.page,
        loadingMore: true,
      ),
    );
    try {
      final next = await _api.getPeople(
        seed: current.seed,
        page: current.page + 1,
      );
      if (isClosed) return;
      emit(
        PeopleLoaded(
          [...current.people, ...next.people],
          seed: current.seed,
          page: next.page,
        ),
      );
    } on ApiException {
      if (!isClosed) {
        emit(
          PeopleLoaded(current.people, seed: current.seed, page: current.page),
        );
      }
    }
  }
}
