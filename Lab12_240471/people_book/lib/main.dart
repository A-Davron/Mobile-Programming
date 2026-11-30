import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubit/people_cubit.dart';
import 'data/people_api.dart';
import 'screens/people_screen.dart';

void main() {
  runApp(const PeopleBookApp());
}

class PeopleBookApp extends StatelessWidget {
  const PeopleBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (_) => PeopleApi(),
      child: BlocProvider(
        create: (context) => PeopleCubit(context.read<PeopleApi>())..load(),
        child: MaterialApp(
          title: 'People Book',
          theme: ThemeData(colorSchemeSeed: Colors.teal),
          home: const PeopleScreen(),
        ),
      ),
    );
  }
}
