import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('an empty store gives the defaults', () async {
    final store = SettingsStore(await SharedPreferences.getInstance());

    expect(store.darkMode, isFalse);
    expect(store.pageSize, 20);
    expect(store.nationalities, isEmpty);
    // The seed is created on the first read, so it is never empty.
    expect(store.seed, isNotEmpty);
  });

  test('values written by one store are read back by the next', () async {
    final first = SettingsStore(await SharedPreferences.getInstance());
    await first.setPageSize(50);
    await first.setNationalities(['us', 'gb', 'nl']);
    await first.setDarkMode(true);
    final seed = first.seed;

    // A second store, as if the app had been restarted.
    final second = SettingsStore(await SharedPreferences.getInstance());

    expect(second.pageSize, 50);
    expect(second.nationalities, ['us', 'gb', 'nl']);
    expect(second.darkMode, isTrue);
    expect(second.seed, seed);
  });
}
