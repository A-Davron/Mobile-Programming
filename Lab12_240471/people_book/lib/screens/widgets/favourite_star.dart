import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubit/favourites_cubit.dart';
import '../../models/person.dart';

/// T18 · the star shown on a tile and on the details screen.
class FavouriteStar extends StatelessWidget {
  const FavouriteStar({super.key, required this.person});

  final Person person;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavouritesCubit, FavouritesState>(
      builder: (context, state) {
        final starred = state is FavouritesLoaded &&
            state.uuids.contains(person.uuid);
        return IconButton(
          tooltip: starred ? 'Remove from favourites' : 'Add to favourites',
          icon: Icon(starred ? Icons.star : Icons.star_border),
          color: starred ? Colors.amber.shade700 : null,
          onPressed: () => context.read<FavouritesCubit>().toggle(person),
        );
      },
    );
  }
}
