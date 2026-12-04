import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:habitflow/database/database_helper.dart';
import 'package:habitflow/models/category_model.dart';
import 'package:habitflow/models/habit_model.dart';

void main() {
  late DatabaseHelper database;
  final now = DateTime(2026, 1, 1, 10);
  Habit createHabit({int? id, HabitFrequency frequency = HabitFrequency.daily}) =>
    Habit(id: id, title: 'Read', description: '', categoryId: 1,
      frequency: frequency, color: 1, icon: 'book', createdAt: now);

  setUpAll(sqfliteFfiInit);
  setUp(() { database = DatabaseHelper(factory: databaseFactoryFfi, path: inMemoryDatabasePath); });
  tearDown(() => database.close());

  test('creates schema version and enables foreign keys', () async {
    final db = await database.database;
    expect(await db.getVersion(), DatabaseHelper.version);
    expect((await db.rawQuery('PRAGMA foreign_keys')).single.values.single, 1);
    expect((await database.readSnapshot()).categories.length, 5);
  });
  test('CRUD, unique daily entry, and soft deletion preserve logs', () async {
    final id = await database.saveHabit(createHabit(), now: now);
    await database.saveHabit(createHabit(id: id, frequency: HabitFrequency.weekdays), now: now);
    expect((await database.readSnapshot()).habits.single.frequency, HabitFrequency.weekdays);
    await database.setDone(id, now, true, now: now);
    await database.setDone(id, now, true, now: now);
    var snapshot = await database.readSnapshot();
    expect(snapshot.logs.length, 1);
    expect(snapshot.logs.single.isDone, true);
    await database.setDone(id, now, false, now: now);
    snapshot = await database.readSnapshot();
    expect(snapshot.logs.single.isDone, false);
    expect(snapshot.logs.single.completedAt, isNull);
    await database.setDone(id, now, true, now: now);
    await database.deleteHabit(id, now: DateTime(2026, 1, 2));
    snapshot = await database.readSnapshot();
    expect(snapshot.habits.single.deletedAt, isNotNull);
    expect(snapshot.logs.single.isDone, true);
    expect(snapshot.revisions.length, 2);
  });
  test('category CRUD and referential restrictions', () async {
    final id = await database.saveCategory(const HabitCategory(name: 'New', color: 1, icon: 'star'));
    await database.saveCategory(HabitCategory(id: id, name: 'Renamed', color: 2, icon: 'book'));
    expect((await database.readSnapshot()).categories.any((c) => c.name == 'Renamed'), true);
    await database.deleteCategory(id);
    await database.saveHabit(createHabit(), now: now);
    await expectLater(database.deleteCategory(1), throwsA(isA<DatabaseException>()));
  });
  test('archive can be reversed and retains old revisions', () async {
    final id = await database.saveHabit(createHabit(), now: now);
    await database.setArchived(id, true, now: DateTime(2026, 1, 2));
    expect((await database.readSnapshot()).habits.single.isArchived, true);
    await database.setArchived(id, false, now: DateTime(2026, 1, 3));
    final snapshot = await database.readSnapshot();
    expect(snapshot.habits.single.isArchived, false);
    expect(snapshot.revisions.length, 3);
  });
  test('cannot record future or unscheduled completion', () async {
    final id = await database.saveHabit(createHabit(frequency: HabitFrequency.weekdays), now: now);
    await expectLater(database.setDone(id, DateTime(2026, 1, 2), true, now: now), throwsArgumentError);
    await expectLater(database.setDone(id, DateTime(2026, 1, 3), true,
      now: DateTime(2026, 1, 4)), throwsStateError);
  });
  test('foreign key and duplicate constraints reject direct invalid inserts', () async {
    final db = await database.database;
    await expectLater(db.insert('habit_logs', {'habit_id': 999, 'date': '2026-01-01',
      'is_done': 0, 'completed_at': null}), throwsA(isA<DatabaseException>()));
    final id = await database.saveHabit(createHabit(), now: now);
    await database.setDone(id, now, true, now: now);
    await expectLater(db.insert('habit_logs', {'habit_id': id, 'date': '2026-01-01',
      'is_done': 0, 'completed_at': null}), throwsA(isA<DatabaseException>()));
  });
}
