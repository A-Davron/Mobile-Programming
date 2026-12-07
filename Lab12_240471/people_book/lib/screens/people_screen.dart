import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/people_cubit.dart';
import '../cubit/settings_cubit.dart';
import 'details_screen.dart';
import 'favourites_screen.dart';
import 'settings_screen.dart';
import 'widgets/person_tile.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('People'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const FavouritesScreen())),
            child: const Text('Favourites'),
          ),
          TextButton(
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
            child: const Text('Settings'),
          ),
        ],
      ),
      // T14 · page size or nationality changed, so the list is loaded again.
      body: BlocListener<SettingsCubit, Settings>(
        listenWhen: (previous, current) =>
            previous.pageSize != current.pageSize ||
            previous.nationalities.join(',') != current.nationalities.join(','),
        listener: (context, _) => context.read<PeopleCubit>().load(),
        child: BlocBuilder<PeopleCubit, PeopleState>(
          builder: (context, state) => switch (state) {
            PeopleLoading() => const Center(child: CircularProgressIndicator()),
            PeopleError(:final message) => _ErrorView(message: message),
            PeopleLoaded() => _PeopleList(state: state),
          },
        ),
      ),
    );
  }
}

class _PeopleList extends StatelessWidget {
  const _PeopleList({required this.state});

  final PeopleLoaded state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PeopleCubit>();
    return RefreshIndicator(
      onRefresh: cubit.refresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: state.people.length + 1,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) {
          if (index == state.people.length) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: OutlinedButton(
                onPressed: state.loadingMore ? null : cubit.loadMore,
                child: state.loadingMore
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text('Load more (${state.people.length} shown)'),
              ),
            );
          }
          final person = state.people[index];
          return PersonTile(
            person: person,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => DetailsScreen(person: person)),
            ),
          );
        },
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              // Retry keeps the same seed.
              onPressed: () => context.read<PeopleCubit>().load(),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
