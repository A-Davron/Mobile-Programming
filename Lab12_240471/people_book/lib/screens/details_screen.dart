import 'package:flutter/material.dart';

import '../models/person.dart';
import 'widgets/favourite_star.dart';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key, required this.person});

  final Person person;

  @override
  Widget build(BuildContext context) {
    final b = person.birthday.toLocal();
    final birthday =
        '${b.year}-${_two(b.month)}-${_two(b.day)} (age ${person.age})';
    return Scaffold(
      appBar: AppBar(
        title: Text(person.fullName),
        actions: [FavouriteStar(person: person)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ClipOval(
              child: Image.network(
                person.picture,
                width: 160,
                height: 160,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox(
                  width: 160,
                  height: 160,
                  child: Icon(Icons.person_outline, size: 80),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            person.fullName,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          _Row(icon: Icons.email_outlined, label: 'Email', value: person.email),
          _Row(icon: Icons.phone_outlined, label: 'Phone', value: person.phone),
          _Row(
            icon: Icons.home_outlined,
            label: 'Address',
            value: '${person.city}, ${person.country}, ${person.postcode}',
          ),
          _Row(icon: Icons.cake_outlined, label: 'Birthday', value: birthday),
          _Row(
            icon: Icons.place_outlined,
            label: 'Coordinates',
            value: '${person.latitude}, ${person.longitude}',
          ),
          _Row(
            icon: Icons.flag_outlined,
            label: 'Nationality',
            value: person.nat,
          ),
          if (person.idValue != null)
            _Row(
              icon: Icons.badge_outlined,
              label: 'ID',
              value: person.idValue!,
            ),
        ],
      ),
    );
  }

  static String _two(int n) => n.toString().padLeft(2, '0');
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(value),
    );
  }
}
