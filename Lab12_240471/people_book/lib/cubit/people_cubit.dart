import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/people_api.dart';
import '../data/settings_store.dart';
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
  PeopleCubit(this._api, this._settings) : super(const PeopleLoading());
  final PeopleApi _api;

  /// T14 · page size, nationalities and the seed all come from the store.
  final SettingsStore _settings;

  /// Retry reuses the saved seed; refresh saves a new one before loading.
  Future<void> load({String? seed}) async {
    if (seed != null) await _settings.setSeed(seed);
    final currentSeed = _settings.seed;
    emit(const PeopleLoading());
    try {
      final page = await _api.getPeople(
        seed: currentSeed,
        results: _settings.pageSize,
        nats: _settings.nationalities,
      );
      if (isClosed) return;
      emit(PeopleLoaded(page.people, seed: page.seed, page: page.page));
    } on ApiException catch (e) {
      if (!isClosed) emit(PeopleError(e.message));
    }
  }

  /// Pull to refresh: a new seed means a new set of people, and it is saved.
  Future<void> refresh() => load(seed: SettingsStore.newSeed());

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
        results: _settings.pageSize,
        nats: _settings.nationalities,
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
