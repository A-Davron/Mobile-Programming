import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/person.dart';

/// Part 5 — favourites saved whole, on the phone.
class FavouritesDb {
  FavouritesDb(this._db);

  final Database _db;

  static const _table = 'favourites';

  /// T19 · version 2 adds the note column.
  static const version = 2;

  // 2. factory and path exist so a test can open a database in memory.
  static Future<FavouritesDb> open({
    DatabaseFactory? factory,
    String? path,
  }) async {
    final f = factory ?? databaseFactory;
    final db = await f.openDatabase(
      path ?? join(await f.getDatabasesPath(), 'people_book.db'),
      options: OpenDatabaseOptions(
        version: version,
        // 3. onCreate runs only when the file does not exist yet.
        onCreate: (db, version) => db.execute('''
          CREATE TABLE $_table (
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
            saved_at   INTEGER NOT NULL,
            note       TEXT
          )'''),
        // T19 · a phone that already has version 1 only gets the new column.
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await db.execute('ALTER TABLE $_table ADD COLUMN note TEXT');
          }
        },
      ),
    );
    return FavouritesDb(db);
  }

  /// [savedAt] is injectable so a test can control the order.
  Future<void> add(Person person, {int? savedAt}) => _db.insert(
    _table,
    {
      ...person.toMap(),
      'saved_at': savedAt ?? DateTime.now().millisecondsSinceEpoch,
    },
    // 4. uuid is the primary key: saving twice replaces the row.
    conflictAlgorithm: ConflictAlgorithm.replace,
  );

  Future<List<Person>> all() async {
    final rows = await _db.query(_table, orderBy: 'saved_at DESC');
    return rows.map(Person.fromMap).toList();
  }

  // 5. values travel in whereArgs, never inside the SQL string.
  Future<void> remove(String uuid) =>
      _db.delete(_table, where: 'uuid = ?', whereArgs: [uuid]);

  /// T17 · is this person already saved?
  Future<bool> isFavourite(String uuid) async {
    final rows = await _db.query(
      _table,
      columns: ['uuid'],
      where: 'uuid = ?',
      whereArgs: [uuid],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  /// T17 · counted by SQL, not by loading every row into Dart.
  Future<int> count() async =>
      Sqflite.firstIntValue(
        await _db.rawQuery('SELECT COUNT(*) FROM $_table'),
      ) ??
      0;

  /// T17 · first or last name, still through ? arguments.
  Future<List<Person>> search(String text) async {
    final pattern = '%$text%';
    final rows = await _db.query(
      _table,
      where: 'first_name LIKE ? OR last_name LIKE ?',
      whereArgs: [pattern, pattern],
      orderBy: 'saved_at DESC',
    );
    return rows.map(Person.fromMap).toList();
  }

  /// T19 · the short note the user writes on a favourite.
  Future<void> updateNote(String uuid, String note) => _db.update(
    _table,
    {'note': note},
    where: 'uuid = ?',
    whereArgs: [uuid],
  );

  /// Every note at once, so one query feeds the whole screen.
  Future<Map<String, String?>> notes() async {
    final rows = await _db.query(_table, columns: ['uuid', 'note']);
    return {
      for (final row in rows) row['uuid'] as String: row['note'] as String?,
    };
  }

  Future<void> close() => _db.close();
}
