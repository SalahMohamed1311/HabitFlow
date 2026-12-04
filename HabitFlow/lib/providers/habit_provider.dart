import 'dart:async';
import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/category_model.dart';
import '../models/habit_model.dart';
import '../models/quote_model.dart';
import '../services/notification_service.dart';
import '../services/preferences_service.dart';
import '../services/quote_service.dart';
import '../services/statistics_engine.dart';
import '../utils/date_utils.dart';

enum CompletionFilter { all, done, notDone }

class HabitProvider extends ChangeNotifier {
  HabitProvider(this._database, this._quotes, this._notifications, this._preferences);
  final DatabaseHelper _database;
  final QuoteService _quotes;
  final NotificationService _notifications;
  final PreferencesService _preferences;
  List<Habit> _habits = [];
  List<HabitCategory> _categories = [];
  StatisticsEngine _statistics = StatisticsEngine(habits: [], logs: [], revisions: []);
  bool _loading = true;
  bool _mutating = false;
  bool _quoteLoading = false;
  bool _disposed = false;
  String? _error;
  String? _reminderWarning;
  QuoteResult _quote = const QuoteResult(Quote.fallback);
  Timer? _midnight;

  List<Habit> get habits => List.unmodifiable(_habits);
  List<Habit> get activeHabits => _habits.where((h) =>
      h.deletedAt == null && !h.isArchived).toList();
  List<Habit> get archivedHabits => _habits.where((h) =>
      h.deletedAt == null && h.isArchived).toList();
  List<HabitCategory> get categories => List.unmodifiable(_categories);
  StatisticsEngine get statistics => _statistics;
  bool get loading => _loading;
  bool get mutating => _mutating;
  bool get quoteLoading => _quoteLoading;
  String? get error => _error;
  String? get reminderWarning => _reminderWarning;
  QuoteResult get quote => _quote;

  void _notify() { if (!_disposed) notifyListeners(); }

  Future<void> initialize() async {
    await reload();
    unawaited(refreshQuote());
    await syncReminders();
    _scheduleMidnight();
  }

  void _scheduleMidnight() {
    _midnight?.cancel();
    final now = DateTime.now();
    final next = DateTime(now.year, now.month, now.day + 1);
    _midnight = Timer(next.difference(now) + const Duration(seconds: 1), () {
      _notify();
      unawaited(refreshQuote());
      _scheduleMidnight();
    });
  }

  Future<void> resume() async {
    _notify();
    _scheduleMidnight();
    await refreshQuote();
    await syncReminders();
  }

  Future<void> reload({bool showLoading = true}) async {
    if (showLoading) _loading = true;
    _error = null;
    _notify();
    try {
      final snapshot = await _database.readSnapshot();
      _habits = snapshot.habits;
      _categories = snapshot.categories;
      _statistics = StatisticsEngine(
        habits: snapshot.habits, logs: snapshot.logs, revisions: snapshot.revisions,
      );
    } catch (_) {
      _error = 'Your local data could not be loaded. Please retry. '
          'Do not uninstall the app; that would remove its database.';
    } finally {
      _loading = false;
      _notify();
    }
  }

  Future<void> refreshQuote({bool force = false}) async {
    if (_quoteLoading) return;
    _quoteLoading = true;
    _notify();
    try {
      _quote = await _quotes.daily(DateTime.now(), refresh: force);
    } finally {
      _quoteLoading = false;
      _notify();
    }
  }

  Future<void> syncReminders() async {
    try {
      await _notifications.sync(_habits, enabled: _preferences.notificationsEnabled);
      _reminderWarning = null;
    } catch (error) {
      _reminderWarning = 'Habits are saved, but reminders need attention: $error';
    }
    _notify();
  }

  Future<void> _write(Future<void> Function() operation) async {
    if (_mutating) throw StateError('Please wait for the previous change.');
    _mutating = true;
    _notify();
    try {
      await operation();
      await reload(showLoading: false);
      if (_error != null) {
        throw StateError('Change saved, but the display could not refresh. Please retry loading.');
      }
      await syncReminders();
    } finally {
      _mutating = false;
      _notify();
    }
  }

  Future<void> saveHabit(Habit habit) => _write(() async {
    await _database.saveHabit(habit, now: DateTime.now());
  });
  Future<void> deleteHabit(int id) => _write(() =>
      _database.deleteHabit(id, now: DateTime.now()));
  Future<void> archiveHabit(int id, bool archived) => _write(() =>
      _database.setArchived(id, archived, now: DateTime.now()));
  Future<void> setDone(int id, DateTime date, bool done) => _write(() =>
      _database.setDone(id, HabitDates.day(date), done, now: DateTime.now()));
  Future<void> saveCategory(HabitCategory category) => _write(() async {
    await _database.saveCategory(category);
  });
  Future<void> deleteCategory(int id) => _write(() => _database.deleteCategory(id));

  List<HabitRecord> records(DateTime date, {
    String search = '', int? categoryId,
    CompletionFilter completion = CompletionFilter.all,
  }) => _statistics.records(date, today: DateTime.now()).where((record) {
    return (categoryId == null || record.revision.categoryId == categoryId) &&
        (search.trim().isEmpty || record.revision.title.toLowerCase()
            .contains(search.trim().toLowerCase())) &&
        (switch (completion) {
          CompletionFilter.all => true,
          CompletionFilter.done => record.isDone,
          CompletionFilter.notDone => !record.isDone,
        });
  }).toList();

  @override
  void dispose() {
    _disposed = true;
    _midnight?.cancel();
    _quotes.dispose();
    super.dispose();
  }
}
