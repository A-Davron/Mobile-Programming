import 'package:flutter/material.dart';

import '../../models/person.dart';
import 'favourite_star.dart';

class PersonTile extends StatelessWidget {
  const PersonTile({super.key, required this.person, this.onTap});

  final Person person;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: ClipOval(
        child: Image.network(
          person.thumbnail,
          width: 48,
          height: 48,
          fit: BoxFit.cover,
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
      subtitle: Text('${person.city}, ${person.country} · ${person.nat}'),
      // T18 · star straight from the list.
      trailing: FavouriteStar(person: person),
    );
  }
}
