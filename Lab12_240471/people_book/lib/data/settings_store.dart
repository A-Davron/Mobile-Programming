import 'package:shared_preferences/shared_preferences.dart';

/// Part 4 — the four settings that survive a restart.
///
/// shared_preferences holds a handful of small values under string keys.
/// No queries, no tables, no encryption: anything bigger or secret belongs
/// somewhere else.
class SettingsStore {
  SettingsStore(this._prefs);

  final SharedPreferences _prefs;

  // 1. keys are constants: a typo in a literal is not a compile error.
  static const _kDarkMode = 'dark_mode';
  static const _kPageSize = 'page_size';
  static const _kNationalities = 'nationalities';
  static const _kSeed = 'seed';

  static const defaultPageSize = 20;

  // 2. reads are synchronous and nullable, so every getter has a default.
  bool get darkMode => _prefs.getBool(_kDarkMode) ?? false;

  // 3. writes are asynchronous: memory changes now, the disk follows.
  Future<void> setDarkMode(bool value) => _prefs.setBool(_kDarkMode, value);

  int get pageSize => _prefs.getInt(_kPageSize) ?? defaultPageSize;

  Future<void> setPageSize(int value) => _prefs.setInt(_kPageSize, value);

  /// T12 · an empty list means "every nationality".
  List<String> get nationalities =>
      _prefs.getStringList(_kNationalities) ?? const [];

  Future<void> setNationalities(List<String> value) =>
      _prefs.setStringList(_kNationalities, value);

  /// T12 · the seed that keeps paging stable. The first read creates one and
  /// saves it, so the same people come back after a restart. The write is not
  /// awaited here because the getter is synchronous; the value in memory is
  /// already correct, and the disk catches up.
  String get seed {
    final saved = _prefs.getString(_kSeed);
    if (saved != null) return saved;
    final fresh = newSeed();
    _prefs.setString(_kSeed, fresh);
    return fresh;
  }

  Future<void> setSeed(String value) => _prefs.setString(_kSeed, value);

  /// A fresh seed: refresh uses this to ask for a different set of people.
  static String newSeed() =>
      DateTime.now().millisecondsSinceEpoch.toRadixString(36);

  /// T12 · forget all four keys.
  Future<void> reset() async {
    for (final key in [_kDarkMode, _kPageSize, _kNationalities, _kSeed]) {
      await _prefs.remove(key);
    }
  }
}
