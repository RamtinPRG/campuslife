import 'dart:convert';

import 'package:drift/drift.dart';

import 'models.dart';

class CampusDatabase extends GeneratedDatabase {
  CampusDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];

  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => const [];

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (_) async {
      await customStatement(
        'CREATE TABLE entries (id TEXT PRIMARY KEY, kind TEXT NOT NULL, parent TEXT REFERENCES entries(id) ON DELETE CASCADE DEFERRABLE INITIALLY DEFERRED, payload TEXT NOT NULL)',
      );
      await customStatement(
        'CREATE INDEX entries_by_parent ON entries(parent, kind)',
      );
      await customStatement(
        'CREATE TABLE settings (id INTEGER PRIMARY KEY CHECK (id = 1), payload TEXT NOT NULL)',
      );
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  Future<({List<Entry> entries, Json settings})?> readState() async {
    final row = await customSelect('SELECT payload FROM settings WHERE id = 1')
        .getSingleOrNull();
    if (row == null) return null;
    final rows = await customSelect(
      'SELECT payload FROM entries ORDER BY rowid',
    ).get();
    return (
      entries: rows
          .map(
            (row) =>
                Entry.fromJson(jsonDecode(row.read<String>('payload')) as Json),
          )
          .toList(),
      settings: jsonDecode(row.read<String>('payload')) as Json,
    );
  }

  Future<void> save(
    List<Entry> entries,
    Json settings,
  ) => transaction(() async {
    await customStatement('DELETE FROM entries');
    await batch((batch) {
      for (final row in entries) {
        batch.customStatement(
          'INSERT INTO entries (id, kind, parent, payload) VALUES (?, ?, ?, ?)',
          [row.id, row.kind.name, row.parent, jsonEncode(row.toJson())],
        );
      }
      batch.customStatement(
        'INSERT OR REPLACE INTO settings (id, payload) VALUES (1, ?)',
        [jsonEncode(settings)],
      );
    });
  });
}
