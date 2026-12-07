import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cubit/favourites_cubit.dart';
import 'cubit/people_cubit.dart';
import 'cubit/settings_cubit.dart';
import 'data/favourites_db.dart';
import 'data/people_api.dart';
import 'data/settings_store.dart';
import 'screens/people_screen.dart';

Future<void> main() async {
  // 4. the plugin talks to Android or iOS, so the binding must exist first.
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  // 2. the database is opened once, before the first frame, and injected.
  final favourites = await FavouritesDb.open();
  // Loading here means the first frame already has the right theme.
  runApp(
    PeopleBookApp(settings: SettingsStore(prefs), favourites: favourites),
  );
}

class PeopleBookApp extends StatelessWidget {
  const PeopleBookApp({
    super.key,
    required this.settings,
    required this.favourites,
  });

  final SettingsStore settings;
  final FavouritesDb favourites;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => PeopleApi()),
        RepositoryProvider.value(value: settings),
        RepositoryProvider.value(value: favourites),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => SettingsCubit(settings)),
          BlocProvider(create: (_) => FavouritesCubit(favourites)..load()),
          BlocProvider(
            create: (context) =>
                PeopleCubit(context.read<PeopleApi>(), settings)..load(),
          ),
        ],
        child: BlocBuilder<SettingsCubit, Settings>(
          builder: (context, state) => MaterialApp(
            title: 'People Book',
            theme: ThemeData(colorSchemeSeed: Colors.teal),
            darkTheme: ThemeData(
              colorSchemeSeed: Colors.teal,
              brightness: Brightness.dark,
            ),
            // T13 · the theme follows the Cubit.
            themeMode: state.darkMode ? ThemeMode.dark : ThemeMode.light,
            home: const PeopleScreen(),
          ),
        ),
      ),
    );
  }
}
