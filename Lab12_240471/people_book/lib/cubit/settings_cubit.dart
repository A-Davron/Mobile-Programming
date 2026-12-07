import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/settings_store.dart';

/// T13 · the settings as one immutable value.
class Settings {
  const Settings({
    required this.darkMode,
    required this.pageSize,
    required this.nationalities,
  });

  final bool darkMode;
  final int pageSize;
  final List<String> nationalities;

  @override
  bool operator ==(Object other) =>
      other is Settings &&
      other.darkMode == darkMode &&
      other.pageSize == pageSize &&
      other.nationalities.join(',') == nationalities.join(',');

  @override
  int get hashCode => Object.hash(darkMode, pageSize, nationalities.join(','));
}

/// Reads the store once in its constructor; every change writes, then emits.
class SettingsCubit extends Cubit<Settings> {
  SettingsCubit(this._store) : super(_read(_store));

  final SettingsStore _store;

  static Settings _read(SettingsStore store) => Settings(
    darkMode: store.darkMode,
    pageSize: store.pageSize,
    nationalities: store.nationalities,
  );

  Future<void> setDarkMode(bool value) async {
    await _store.setDarkMode(value);
    emit(_read(_store));
  }

  Future<void> setPageSize(int value) async {
    await _store.setPageSize(value);
    emit(_read(_store));
  }

  /// Tapping a chip adds or removes one nationality code.
  Future<void> toggleNationality(String code) async {
    final next = [...state.nationalities];
    next.contains(code) ? next.remove(code) : next.add(code);
    await _store.setNationalities(next);
    emit(_read(_store));
  }

  Future<void> reset() async {
    await _store.reset();
    emit(_read(_store));
  }
}
