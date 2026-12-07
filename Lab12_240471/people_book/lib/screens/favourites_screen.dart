import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../models/person.dart';
import 'details_screen.dart';

/// T18, T19 · count, search, newest first, swipe to delete and a note.
class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FavouritesCubit>();
    return Scaffold(
      appBar: AppBar(title: const Text('Favourites')),
      body: BlocBuilder<FavouritesCubit, FavouritesState>(
        builder: (context, state) => switch (state) {
          FavouritesLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          FavouritesLoaded() => Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search a name…',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: cubit.search,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Align(
                  alignment: Alignment.centerLeft,
                  // COUNT(*) from SQL.
                  child: Text('${state.total} favourites'),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: state.people.isEmpty
                    ? Center(
                        child: Text(
                          state.query.isEmpty
                              ? 'No favourites yet'
                              : 'Nothing matches "${state.query}"',
                        ),
                      )
                    : ListView.separated(
                        itemCount: state.people.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final person = state.people[index];
                          return Dismissible(
                            key: ValueKey(person.uuid),
                            background: Container(
                              color: Colors.red,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 16),
                              child: const Icon(
                                Icons.delete,
                                color: Colors.white,
                              ),
                            ),
                            direction: DismissDirection.endToStart,
                            onDismissed: (_) => cubit.toggle(person),
                            child: _FavouriteTile(
                              person: person,
                              note: state.notes[person.uuid],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        },
      ),
    );
  }
}

class _FavouriteTile extends StatelessWidget {
  const _FavouriteTile({required this.person, required this.note});

  final Person person;
  final String? note;

  Future<void> _editNote(BuildContext context) async {
    final cubit = context.read<FavouritesCubit>();
    final controller = TextEditingController(text: note ?? '');
    final saved = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Note on ${person.firstName}'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 80,
          decoration: const InputDecoration(hintText: 'Where you met, why…'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (saved != null) await cubit.setNote(person.uuid, saved);
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => DetailsScreen(person: person)),
      ),
      leading: ClipOval(
        child: Image.network(
          person.thumbnail,
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          // Airplane mode: the row still works, only the photo is missing.
          errorBuilder: (_, _, _) => const SizedBox(
            width: 48,
            height: 48,
            child: Icon(Icons.person_outline),
          ),
        ),
      ),
      title: Text(
        person.fullName,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        (note == null || note!.isEmpty)
            ? '${person.city}, ${person.country} · ${person.nat}'
            : note!,
      ),
      trailing: IconButton(
        tooltip: 'Note',
        icon: const Icon(Icons.edit_note),
        onPressed: () => _editNote(context),
      ),
    );
  }
}
