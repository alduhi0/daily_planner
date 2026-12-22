import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../db/database_helper.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';
import '../services/notification_service.dart';

class HabitProvider extends ChangeNotifier {
  final _uuid = const Uuid();
  List<Habit> _habits = [];
  List<HabitLog> _logs = [];

  List<Habit> get habits => _habits.where((h) => !h.archived).toList();
  List<Habit> get archivedHabits => _habits.where((h) => h.archived).toList();

  static String dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  List<Habit> habitsForDate(DateTime date) {
    return habits.where((h) => h.appliesOn(date)).toList();
  }

  bool isDone(String habitId, DateTime date) {
    final key = dateKey(date);
    return _logs.any((l) => l.habitId == habitId && l.date == key && l.done);
  }

  /// Completion rate for a habit over the last [days] days it was scheduled.
  double completionRate(String habitId, {int days = 7}) {
    final habit = _habits.firstWhere((h) => h.id == habitId);
    final today = DateTime.now();
    int scheduled = 0;
    int done = 0;
    for (int i = 0; i < days; i++) {
      final d = today.subtract(Duration(days: i));
      if (habit.appliesOn(d)) {
        scheduled++;
        if (isDone(habitId, d)) done++;
      }
    }
    if (scheduled == 0) return 0;
    return done / scheduled;
  }

  /// Number of consecutive scheduled days (ending today or yesterday) the
  /// habit was completed. Breaks as soon as a scheduled day was missed.
  int currentStreak(String habitId) {
    final habit = _habits.firstWhere((h) => h.id == habitId);
    var streak = 0;
    var cursor = DateTime.now();
    // If today is scheduled but not done yet, start counting from yesterday
    // so an in-progress day doesn't prematurely break the streak.
    if (habit.appliesOn(cursor) && !isDone(habitId, cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    for (var i = 0; i < 365; i++) {
      if (habit.appliesOn(cursor)) {
        if (isDone(habitId, cursor)) {
          streak++;
        } else {
          break;
        }
      }
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  Future<void> load() async {
    final db = await DatabaseHelper.instance.database;
    final habitRows = await db.query('habits');
    final logRows = await db.query('habit_logs');
    _habits = habitRows.map((r) => Habit.fromMap(r)).toList();
    _logs = logRows.map((r) => HabitLog.fromMap(r)).toList();
    notifyListeners();
  }

  Future<ScheduleResult> addHabit({
    required String name,
    String notes = '',
    List<int> weekdays = const [],
    String? reminderTime,
    bool notificationsEnabled = true,
  }) async {
    final habit = Habit(
      id: _uuid.v4(),
      name: name,
      notes: notes,
      weekdays: weekdays,
      reminderTime: reminderTime,
      notificationsEnabled: notificationsEnabled,
      createdAt: DateTime.now().toIso8601String(),
    );
    final db = await DatabaseHelper.instance.database;
    await db.insert('habits', habit.toMap());
    _habits.add(habit);
    notifyListeners();
    return _syncNotifications(habit);
  }

  Future<ScheduleResult> updateHabit(
    String id, {
    required String name,
    List<int> weekdays = const [],
    String? reminderTime,
    required bool notificationsEnabled,
  }) async {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index == -1) return ScheduleResult.error;
    final updated = _habits[index].copyWith(
      name: name,
      weekdays: weekdays,
      reminderTime: reminderTime,
      clearReminderTime: reminderTime == null,
      notificationsEnabled: notificationsEnabled,
    );
    final db = await DatabaseHelper.instance.database;
    await db
        .update('habits', updated.toMap(), where: 'id = ?', whereArgs: [id]);
    _habits[index] = updated;
    notifyListeners();
    return _syncNotifications(updated);
  }

  Future<ScheduleResult> _syncNotifications(Habit habit) {
    if (habit.notificationsEnabled) {
      return NotificationService.instance.scheduleForHabit(habit);
    } else {
      NotificationService.instance.cancelForHabit(habit.id);
      return Future.value(ScheduleResult.disabled);
    }
  }

  Future<void> archiveHabit(String id) async {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index == -1) return;
    final updated = _habits[index].copyWith(archived: true);
    final db = await DatabaseHelper.instance.database;
    await db
        .update('habits', updated.toMap(), where: 'id = ?', whereArgs: [id]);
    _habits[index] = updated;
    notifyListeners();
    NotificationService.instance.cancelForHabit(id);
  }

  Future<void> unarchiveHabit(String id) async {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index == -1) return;
    final updated = _habits[index].copyWith(archived: false);
    final db = await DatabaseHelper.instance.database;
    await db
        .update('habits', updated.toMap(), where: 'id = ?', whereArgs: [id]);
    _habits[index] = updated;
    notifyListeners();
    _syncNotifications(updated);
  }

  Future<void> deleteHabitPermanently(String id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('habit_logs', where: 'habitId = ?', whereArgs: [id]);
    await db.delete('habits', where: 'id = ?', whereArgs: [id]);
    _habits.removeWhere((h) => h.id == id);
    _logs.removeWhere((l) => l.habitId == id);
    notifyListeners();
    NotificationService.instance.cancelForHabit(id);
  }

  Future<void> toggleHabitDone(String habitId, DateTime date) async {
    final key = dateKey(date);
    final db = await DatabaseHelper.instance.database;
    final existingIndex =
        _logs.indexWhere((l) => l.habitId == habitId && l.date == key);

    if (existingIndex == -1) {
      final log = HabitLog(id: _uuid.v4(), habitId: habitId, date: key, done: true);
      await db.insert('habit_logs', log.toMap());
      _logs.add(log);
    } else {
      final current = _logs[existingIndex];
      final updated = HabitLog(
          id: current.id, habitId: habitId, date: key, done: !current.done);
      await db.update('habit_logs', updated.toMap(),
          where: 'id = ?', whereArgs: [current.id]);
      _logs[existingIndex] = updated;
    }
    notifyListeners();
  }
}
