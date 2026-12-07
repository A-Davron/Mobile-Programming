import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/models/people_page.dart';
import 'package:people_book/models/person.dart';

void main() {
  test(
    'fixture gives three people with String postcode and double coordinates',
    () {
      final json = jsonDecode(
        File('test/fixtures/people.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final page = PeoplePage.fromJson(json);

      expect(page.people, hasLength(3));
      expect(page.seed, 'lab12');
      expect(page.page, 1);
      for (final p in page.people) {
        expect(p.postcode, isA<String>());
        expect(p.latitude, isA<double>());
        expect(p.longitude, isA<double>());
      }
      expect(page.people.first.firstName, 'Douglas');
      expect(page.people.first.latitude, 87.3217);
    },
  );

  test('int postcode and null id.value do not crash', () {
    final person = Person.fromJson({
      'name': {'title': 'Mr', 'first': 'Test', 'last': 'Person'},
      'location': {
        'city': 'Austin',
        'country': 'United States',
        'postcode': 12345,
        'coordinates': {'latitude': '-69.8246', 'longitude': '12.5'},
      },
      'email': 'test@example.com',
      'login': {'uuid': 'abc-123'},
      'dob': {'date': '1990-05-17T10:00:00.000Z', 'age': 36},
      'phone': '555-0100',
      'id': {'name': '', 'value': null},
      'picture': {
        'large': 'https://example.com/large.jpg',
        'thumbnail': 'https://example.com/thumb.jpg',
      },
      'nat': 'US',
    });

    expect(person.postcode, '12345');
    expect(person.idValue, isNull);
    expect(person.latitude, -69.8246);
    expect(person.birthday, DateTime.utc(1990, 5, 17, 10));
    expect(person.fullName, 'Test Person');
  });
}
