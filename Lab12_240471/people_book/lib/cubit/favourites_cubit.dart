import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/favourites_db.dart';
import '../models/person.dart';

sealed class FavouritesState {
  const FavouritesState();
}

final class FavouritesLoading extends FavouritesState {
  const FavouritesLoading();
}

final class FavouritesLoaded extends FavouritesState {
  const FavouritesLoaded(
    this.people, {
    required this.uuids,
    required this.notes,
    required this.total,
    this.query = '',
  });

  /// The rows shown right now: every favourite, or the search result.
  final List<Person> people;

  /// T18 · the uuids of every favourite, so a star knows its state at a glance.
  final Set<String> uuids;
  final Map<String, String?> notes;

  /// COUNT(*) over the whole table, not the length of [people].
  final int total;
  final String query;
}

class FavouritesCubit extends Cubit<FavouritesState> {
  FavouritesCubit(this._db) : super(const FavouritesLoading());

  final FavouritesDb _db;

  Future<void> load({String query = ''}) async {
    final people = query.isEmpty ? await _db.all() : await _db.search(query);
    final all = await _db.all();
    if (isClosed) return;
    emit(
      FavouritesLoaded(
        people,
        uuids: {for (final person in all) person.uuid},
        notes: await _db.notes(),
        total: await _db.count(),
        query: query,
      ),
    );
  }

  /// T18 · star on, star off.
  Future<void> toggle(Person person) async {
    if (await _db.isFavourite(person.uuid)) {
      await _db.remove(person.uuid);
    } else {
      await _db.add(person);
    }
    await load(query: _query);
  }

  Future<void> search(String query) => load(query: query);

  Future<void> setNote(String uuid, String note) async {
    await _db.updateNote(uuid, note);
    await load(query: _query);
  }

  String get _query => switch (state) {
    FavouritesLoaded(:final query) => query,
    _ => '',
  };
}
