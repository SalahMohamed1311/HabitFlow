import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/category_model.dart';
import '../models/habit_log_model.dart';
import '../models/habit_model.dart';
import '../utils/date_utils.dart';

class DatabaseSnapshot {
  const DatabaseSnapshot(this.habits, this.categories, this.logs, this.revisions);
  final List<Habit> habits;
  final List<HabitCategory> categories;
  final List<HabitLog> logs;
  final List<HabitRevision> revisions;
}

/// Injectable factory/path permit desktop FFI database tests without changing
/// production code. The mobile application uses sqflite's default factory.
class DatabaseHelper {
  DatabaseHelper({DatabaseFactory? factory, String? path})
      : _factory = factory ?? databaseFactory,
        _path = path;

  static const version = 2;
  final DatabaseFactory _factory;
  final String? _path;
  Database? _database;
  Future<Database>? _opening;

  Future<Database> get database async {
    if (_database != null) return _database!;
    return _opening ??= _open();
  }

  Future<Database> _open() async {
    try {
      final path = _path ?? p.join(await getDatabasesPath(), 'habitflow.db');
      final db = await _factory.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: version,
          onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
          onCreate: (db, version) async {
            await _createV1(db);
            await _upgrade(db, 1, version);
            await _seed(db);
          },
          onUpgrade: _upgrade,
        ),
      );
      _database = db;
      return db;
    } catch (_) {
      _opening = null;
      rethrow;
    }
  }

  static Future<void> _createV1(Database db) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL COLLATE NOCASE UNIQUE CHECK(length(trim(name)) > 0),
        color INTEGER NOT NULL,
        icon TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE habits (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL CHECK(length(trim(title)) BETWEEN 1 AND 80),
        description TEXT NOT NULL DEFAULT '',
        category_id INTEGER NOT NULL REFERENCES categories(id) ON DELETE RESTRICT,
        frequency TEXT NOT NULL CHECK(frequency IN ('daily','weekdays','weekends')),
        color INTEGER NOT NULL,
        icon TEXT NOT NULL,
        reminder_time TEXT,
        created_at TEXT NOT NULL,
        is_archived INTEGER NOT NULL DEFAULT 0 CHECK(is_archived IN (0,1))
      )
    ''');
    await db.execute('''
      CREATE TABLE habit_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        habit_id INTEGER NOT NULL REFERENCES habits(id) ON DELETE RESTRICT,
        date TEXT NOT NULL CHECK(length(date) = 10),
        is_done INTEGER NOT NULL CHECK(is_done IN (0,1)),
        completed_at TEXT,
        UNIQUE(habit_id, date),
        CHECK((is_done = 1 AND completed_at IS NOT NULL) OR
              (is_done = 0 AND completed_at IS NULL))
      )
    ''');
    await db.execute('CREATE INDEX idx_logs_date ON habit_logs(date)');
    await db.execute('CREATE INDEX idx_habits_category ON habits(category_id)');
  }

  /// Version 2 adds tombstones and schedule history without deleting v1 data.
  /// A v1 database cannot reconstruct edits made before this migration: its
  /// current habit values become the baseline from the creation date.
  static Future<void> _upgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2 && newVersion >= 2) {
      await db.execute('ALTER TABLE habits ADD COLUMN deleted_at TEXT');
      await db.execute('''
        CREATE TABLE habit_revisions (
          habit_id INTEGER NOT NULL REFERENCES habits(id) ON DELETE RESTRICT,
          effective_from TEXT NOT NULL,
          title TEXT NOT NULL,
          category_id INTEGER NOT NULL REFERENCES categories(id) ON DELETE RESTRICT,
          frequency TEXT NOT NULL CHECK(frequency IN ('daily','weekdays','weekends')),
          color INTEGER NOT NULL,
          icon TEXT NOT NULL,
          is_active INTEGER NOT NULL CHECK(is_active IN (0,1)),
          PRIMARY KEY(habit_id, effective_from)
        )
      ''');
      await db.execute('''
        INSERT INTO habit_revisions
          (habit_id,effective_from,title,category_id,frequency,color,icon,is_active)
        SELECT id,substr(created_at,1,10),title,category_id,frequency,color,icon,
          CASE WHEN is_archived = 0 THEN 1 ELSE 0 END FROM habits
      ''');
    }
  }

  static Future<void> _seed(Database db) async {
    for (final category in const [
      HabitCategory(name: 'Wellness', color: 0xFF167D6B, icon: 'spa'),
      HabitCategory(name: 'Learning', color: 0xFF6654C0, icon: 'book'),
      HabitCategory(name: 'Fitness', color: 0xFFD17638, icon: 'fitness'),
      HabitCategory(name: 'Mindfulness', color: 0xFF3979B0, icon: 'mind'),
      HabitCategory(name: 'Personal', color: 0xFFBB527F, icon: 'star'),
    ]) {
      await db.insert('categories', category.toMap());
    }
  }

  Future<DatabaseSnapshot> readSnapshot() async {
    final db = await database;
    return db.transaction((txn) async => DatabaseSnapshot(
          (await txn.query('habits', orderBy: 'created_at DESC'))
              .map(Habit.fromMap).toList(),
          (await txn.query('categories', orderBy: 'name COLLATE NOCASE'))
              .map(HabitCategory.fromMap).toList(),
          (await txn.query('habit_logs', orderBy: 'date'))
              .map(HabitLog.fromMap).toList(),
          (await txn.query('habit_revisions', orderBy: 'effective_from'))
              .map(HabitRevision.fromMap).toList(),
        ));
  }

  static void _validate(Habit habit) {
    if (habit.title.trim().isEmpty || habit.title.trim().length > 80) {
      throw ArgumentError('Habit title must contain 1–80 characters.');
    }
    if (habit.description.length > 1000) {
      throw ArgumentError('Description must contain at most 1000 characters.');
    }
    final reminder = habit.reminderTime;
    if (reminder != null &&
        !RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(reminder)) {
      throw ArgumentError('Reminder must be HH:mm.');
    }
  }

  static Future<void> _revision(
    Transaction txn, Habit habit, DateTime date,
  ) async {
    final values = HabitRevision.snapshot(habit, date);
    // UPDATE + INSERT IGNORE avoids SQLite REPLACE delete semantics.
    final changed = await txn.update(
      'habit_revisions', values,
      where: 'habit_id = ? AND effective_from = ?',
      whereArgs: [habit.id, HabitDates.key(date)],
    );
    if (changed == 0) await txn.insert('habit_revisions', values);
  }

  Future<int> saveHabit(Habit habit, {required DateTime now}) async {
    _validate(habit);
    final db = await database;
    return db.transaction((txn) async {
      final values = habit.toMap()..remove('id');
      if (habit.id == null) {
        values['created_at'] = now.toIso8601String();
        values['deleted_at'] = null;
        values['is_archived'] = 0;
        final id = await txn.insert('habits', values);
        final saved = Habit.fromMap({...values, 'id': id});
        await _revision(txn, saved, now);
        return id;
      }
      final existing = await txn.query('habits',
          where: 'id = ? AND deleted_at IS NULL', whereArgs: [habit.id]);
      if (existing.isEmpty) throw StateError('Habit no longer exists.');
      // Creation and deletion metadata cannot be overwritten by a stale form.
      values['created_at'] = existing.single['created_at'];
      values['deleted_at'] = null;
      await txn.update('habits', values,
          where: 'id = ?', whereArgs: [habit.id]);
      await _revision(txn, Habit.fromMap({...values, 'id': habit.id}), now);
      return habit.id!;
    });
  }

  /// User deletion is a tombstone: completed logs and past schedules survive.
  Future<void> deleteHabit(int id, {required DateTime now}) async {
    final db = await database;
    await db.transaction((txn) async {
      final rows = await txn.query('habits', where: 'id = ?', whereArgs: [id]);
      if (rows.isEmpty) throw StateError('Habit not found.');
      final values = Map<String, Object?>.from(rows.single)
        ..['deleted_at'] = now.toIso8601String()
        ..['is_archived'] = 1;
      await txn.update('habits', values, where: 'id = ?', whereArgs: [id]);
      await _revision(txn, Habit.fromMap(values), now);
    });
  }

  Future<void> setArchived(int id, bool archived, {required DateTime now}) async {
    final db = await database;
    await db.transaction((txn) async {
      final rows = await txn.query('habits',
          where: 'id = ? AND deleted_at IS NULL', whereArgs: [id]);
      if (rows.isEmpty) throw StateError('Habit not found.');
      final values = Map<String, Object?>.from(rows.single)
        ..['is_archived'] = archived ? 1 : 0;
      await txn.update('habits', values, where: 'id = ?', whereArgs: [id]);
      await _revision(txn, Habit.fromMap(values), now);
    });
  }

  Future<void> setDone(int habitId, DateTime date, bool done,
      {required DateTime now}) async {
    if (HabitDates.day(date).isAfter(HabitDates.day(now))) {
      throw ArgumentError('Future completion is not allowed.');
    }
    final db = await database;
    await db.transaction((txn) async {
      final rows = await txn.query('habit_revisions',
          where: 'habit_id = ? AND effective_from <= ?',
          whereArgs: [habitId, HabitDates.key(date)],
          orderBy: 'effective_from DESC', limit: 1);
      final previous = await txn.query('habit_logs',
          where: 'habit_id = ? AND date = ?',
          whereArgs: [habitId, HabitDates.key(date)]);
      final revision = rows.isEmpty ? null : HabitRevision.fromMap(rows.single);
      final scheduled = revision != null && revision.isActive &&
          revision.frequency.includes(date);
      // Existing entries may be corrected even after today's archive/edit.
      if (!scheduled && previous.isEmpty) {
        throw StateError('Habit was not scheduled on this date.');
      }
      final values = HabitLog(
        habitId: habitId, date: date, isDone: done,
        completedAt: done ? now : null,
      ).toMap();
      if (previous.isEmpty) {
        await txn.insert('habit_logs', values);
      } else {
        if (done && previous.single['is_done'] == 1) return;
        await txn.update('habit_logs', values,
            where: 'habit_id = ? AND date = ?',
            whereArgs: [habitId, HabitDates.key(date)]);
      }
    });
  }

  Future<int> saveCategory(HabitCategory category) async {
    if (category.name.trim().isEmpty || category.name.trim().length > 40) {
      throw ArgumentError('Category name must contain 1–40 characters.');
    }
    final db = await database;
    final values = category.toMap()..remove('id');
    if (category.id == null) return db.insert('categories', values);
    final count = await db.update('categories', values,
        where: 'id = ?', whereArgs: [category.id]);
    if (count != 1) throw StateError('Category not found.');
    return category.id!;
  }

  /// Referenced categories cannot be deleted, including historical references.
  Future<void> deleteCategory(int id) async {
    final db = await database;
    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    final opening = _opening;
    if (opening != null) await opening;
    await _database?.close();
    _database = null;
    _opening = null;
  }
}
