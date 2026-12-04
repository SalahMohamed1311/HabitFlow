import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:habitflow/database/database_helper.dart';

void main() {
  setUpAll(sqfliteFfiInit);
  test('v1 to v2 preserves an existing habit and completion', () async {
    final directory = await Directory.systemTemp.createTemp('habitflow_migration_');
    final path = '${directory.path}/legacy.db';
    DatabaseHelper? upgraded;
    try {
      final legacy = await databaseFactoryFfi.openDatabase(path,
        options: OpenDatabaseOptions(version: 1, onCreate: (db, _) async {
          await db.execute('CREATE TABLE categories (id INTEGER PRIMARY KEY, name TEXT NOT NULL, color INTEGER NOT NULL, icon TEXT NOT NULL)');
          await db.execute('''CREATE TABLE habits (
            id INTEGER PRIMARY KEY, title TEXT NOT NULL, description TEXT NOT NULL,
            category_id INTEGER NOT NULL REFERENCES categories(id),
            frequency TEXT NOT NULL, color INTEGER NOT NULL, icon TEXT NOT NULL,
            reminder_time TEXT, created_at TEXT NOT NULL, is_archived INTEGER NOT NULL
          )''');
          await db.execute('''CREATE TABLE habit_logs (
            id INTEGER PRIMARY KEY, habit_id INTEGER NOT NULL REFERENCES habits(id),
            date TEXT NOT NULL, is_done INTEGER NOT NULL, completed_at TEXT,
            UNIQUE(habit_id,date)
          )''');
          await db.insert('categories', {'id': 1, 'name': 'Health', 'color': 1, 'icon': 'spa'});
          await db.insert('habits', {'id': 1, 'title': 'Read', 'description': '',
            'category_id': 1, 'frequency': 'daily', 'color': 1, 'icon': 'book',
            'reminder_time': null, 'created_at': '2026-01-01T10:00:00.000', 'is_archived': 0});
          await db.insert('habit_logs', {'id': 1, 'habit_id': 1, 'date': '2026-01-01',
            'is_done': 1, 'completed_at': '2026-01-01T11:00:00.000'});
        }));
      await legacy.close();
      upgraded = DatabaseHelper(factory: databaseFactoryFfi, path: path);
      final snapshot = await upgraded.readSnapshot();
      expect(snapshot.habits.single.title, 'Read');
      expect(snapshot.habits.single.deletedAt, isNull);
      expect(snapshot.logs.single.isDone, true);
      expect(snapshot.revisions.single.effectiveFrom, DateTime(2026, 1, 1));
      expect(await (await upgraded.database).getVersion(), 2);
    } finally {
      await upgraded?.close();
      await directory.delete(recursive: true);
    }
  });
}
