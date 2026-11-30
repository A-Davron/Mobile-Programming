import 'person.dart';

class PeoplePage {
  const PeoplePage({
    required this.people,
    required this.seed,
    required this.page,
  });

  final List<Person> people;
  final String seed;
  final int page;

  factory PeoplePage.fromJson(Map<String, dynamic> json) {
    final info = json['info'] as Map<String, dynamic>;
    return PeoplePage(
      people: (json['results'] as List)
          .map((p) => Person.fromJson(p as Map<String, dynamic>))
          .toList(),
      seed: info['seed'] as String,
      page: info['page'] as int,
    );
  }
}
