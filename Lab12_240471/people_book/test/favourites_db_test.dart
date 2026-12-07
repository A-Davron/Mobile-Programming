import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/favourites_db.dart';
import 'package:people_book/models/person.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Person person(String uuid, {String first = 'Ada', String last = 'Lovelace'}) =>
    Person(
      uuid: uuid,
      firstName: first,
      lastName: last,
      email: '$first@example.com',
      phone: '555',
      city: 'London',
      country: 'United Kingdom',
      postcode: 'NW1',
      nat: 'GB',
      age: 36,
      thumbnail: 'https://example.com/t.jpg',
      picture: 'https://example.com/p.jpg',
      birthday: DateTime.utc(1815, 12, 10),
      latitude: 51.5,
      longitude: -0.12,
      idValue: null,
    );

void main() {
  sqfliteFfiInit();

  late FavouritesDb db;

  setUp(() async {
    db = await FavouritesDb.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });

  tearDown(() => db.close());

  test('all() is newest first and the same person never duplicates', () async {
    await db.add(person('a', first: 'Ada'), savedAt: 1000);
    await db.add(person('b', first: 'Grace'), savedAt: 2000);

    expect((await db.all()).map((p) => p.firstName), ['Grace', 'Ada']);
    expect(await db.count(), 2);

    // The uuid is the primary key, so this replaces the row.
    await db.add(person('a', first: 'Ada'), savedAt: 3000);
    expect(await db.count(), 2);
    expect((await db.all()).first.firstName, 'Ada');
  });

  test('after remove, isFavourite is false', () async {
    await db.add(person('a'));
    expect(await db.isFavourite('a'), isTrue);

    await db.remove('a');

    expect(await db.isFavourite('a'), isFalse);
    expect(await db.count(), 0);
  });

  test('search uses ? arguments and survives a quote in the name', () async {
    await db.add(person('a', last: "O'Brien"), savedAt: 1000);
    await db.add(person('b', last: 'Smith'), savedAt: 2000);

    expect((await db.search("O'Brien")).map((p) => p.uuid), ['a']);
    expect((await db.search('smi')).map((p) => p.uuid), ['b']);
  });

  test('T19 · a version 1 database gains the note column, keeping its rows',
      () async {
    // A file, not memory: the database has to survive being closed.
    final dir = await Directory.systemTemp.createTemp('people_book_test');
    final path = '${dir.path}/people_book.db';

    // Open it exactly as version 1 did, with no note column.
    final v1 = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) => db.execute('''
          CREATE TABLE favourites (
            uuid       TEXT PRIMARY KEY,
            first_name TEXT    NOT NULL,
            last_name  TEXT    NOT NULL,
            email      TEXT    NOT NULL,
            phone      TEXT    NOT NULL,
            city       TEXT    NOT NULL,
            country    TEXT    NOT NULL,
            postcode   TEXT    NOT NULL,
            nat        TEXT    NOT NULL,
            age        INTEGER NOT NULL,
            thumbnail  TEXT    NOT NULL,
            picture    TEXT    NOT NULL,
            birthday   INTEGER NOT NULL,
            latitude   REAL    NOT NULL,
            longitude  REAL    NOT NULL,
            id_value   TEXT,
            saved_at   INTEGER NOT NULL
          )'''),
      ),
    );
    await v1.insert('favourites', {
      ...person('old').toMap(),
      'saved_at': 1000,
    });
    await v1.close();

    // Reopening with the real class runs onUpgrade.
    final upgraded = await FavouritesDb.open(
      factory: databaseFactoryFfi,
      path: path,
    );
    expect(await upgraded.count(), 1, reason: 'the old row is still there');

    await upgraded.updateNote('old', 'met at the lab');
    expect((await upgraded.notes())['old'], 'met at the lab');

    await upgraded.close();
    await dir.delete(recursive: true);
  });
}
