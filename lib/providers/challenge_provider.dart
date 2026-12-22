import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../db/database_helper.dart';
import '../models/challenge.dart';
import '../models/challenge_log.dart';

class ChallengeProvider extends ChangeNotifier {
  final _uuid = const Uuid();
  List<Challenge> _challenges = [];
  List<ChallengeTask> _tasks = [];
  List<ChallengeLog> _logs = [];

  List<Challenge> get challenges =>
      _challenges.where((c) => !c.archived).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  static String dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  List<ChallengeTask> tasksFor(String challengeId) =>
      _tasks.where((t) => t.challengeId == challengeId).toList();

  /// All (challenge, task) pairs active on [date], across all challenges.
  List<({Challenge challenge, ChallengeTask task})> tasksForDate(DateTime date) {
    final result = <({Challenge challenge, ChallengeTask task})>[];
    for (final challenge in challenges) {
      if (!challenge.includesDate(date)) continue;
      for (final task in tasksFor(challenge.id)) {
        result.add((challenge: challenge, task: task));
      }
    }
    return result;
  }

  bool isTaskDone(String taskId, DateTime date) {
    final key = dateKey(date);
    return _logs.any((l) => l.taskId == taskId && l.date == key && l.done);
  }

  /// Fraction of tasks completed today for a challenge (0..1).
  double todayProgress(Challenge challenge) {
    final tasks = tasksFor(challenge.id);
    if (tasks.isEmpty) return 0;
    final done = tasks.where((t) => isTaskDone(t.id, DateTime.now())).length;
    return done / tasks.length;
  }

  /// Fraction of the challenge's days elapsed (0..1), clamped.
  double daysProgress(Challenge challenge) {
    final idx = challenge.dayIndexFor(DateTime.now());
    final elapsed = idx.clamp(0, challenge.totalDays);
    return elapsed / challenge.totalDays;
  }

  Future<void> load() async {
    final db = await DatabaseHelper.instance.database;
    final challengeRows = await db.query('challenges');
    final taskRows = await db.query('challenge_tasks');
    final logRows = await db.query('challenge_logs');
    _challenges = challengeRows.map((r) => Challenge.fromMap(r)).toList();
    _tasks = taskRows.map((r) => ChallengeTask.fromMap(r)).toList();
    _logs = logRows.map((r) => ChallengeLog.fromMap(r)).toList();
    notifyListeners();
  }

  Future<void> addChallenge({
    required String name,
    required int totalDays,
    required DateTime startDate,
    required List<({String title, bool hasTime, String? time})> tasks,
  }) async {
    final challenge = Challenge(
      id: _uuid.v4(),
      name: name,
      totalDays: totalDays,
      startDate: dateKey(startDate),
      createdAt: DateTime.now().toIso8601String(),
    );
    final db = await DatabaseHelper.instance.database;
    await db.insert('challenges', challenge.toMap());
    _challenges.add(challenge);

    for (final t in tasks) {
      final task = ChallengeTask(
        id: _uuid.v4(),
        challengeId: challenge.id,
        title: t.title,
        hasTime: t.hasTime,
        time: t.time,
      );
      await db.insert('challenge_tasks', task.toMap());
      _tasks.add(task);
    }
    notifyListeners();
  }

  /// Applies edits to a challenge and reconciles its task list: tasks carrying
  /// an existing id are updated in place (so their completion history is kept),
  /// ones missing from the list are removed along with their logs, and the rest
  /// are inserted.
  Future<void> updateChallenge(
    String challengeId, {
    required String name,
    required int totalDays,
    required List<({String? id, String title, bool hasTime, String? time})> tasks,
  }) async {
    final index = _challenges.indexWhere((c) => c.id == challengeId);
    if (index == -1) return;

    final db = await DatabaseHelper.instance.database;
    final existing = _challenges[index];
    final updated = Challenge(
      id: existing.id,
      name: name,
      totalDays: totalDays,
      startDate: existing.startDate,
      createdAt: existing.createdAt,
      archived: existing.archived,
    );
    await db.update('challenges', updated.toMap(),
        where: 'id = ?', whereArgs: [challengeId]);
    _challenges[index] = updated;

    final keptIds = tasks.map((t) => t.id).whereType<String>().toSet();
    final removed = _tasks
        .where((t) => t.challengeId == challengeId && !keptIds.contains(t.id))
        .map((t) => t.id)
        .toList();
    for (final taskId in removed) {
      await db.delete('challenge_logs', where: 'taskId = ?', whereArgs: [taskId]);
      await db.delete('challenge_tasks', where: 'id = ?', whereArgs: [taskId]);
    }
    _logs.removeWhere((l) => removed.contains(l.taskId));
    _tasks.removeWhere((t) => removed.contains(t.id));

    for (final t in tasks) {
      if (t.id != null) {
        final i = _tasks.indexWhere((x) => x.id == t.id);
        if (i == -1) continue;
        final task = ChallengeTask(
          id: t.id!,
          challengeId: challengeId,
          title: t.title,
          hasTime: t.hasTime,
          time: t.time,
        );
        await db.update('challenge_tasks', task.toMap(),
            where: 'id = ?', whereArgs: [t.id]);
        _tasks[i] = task;
      } else {
        final task = ChallengeTask(
          id: _uuid.v4(),
          challengeId: challengeId,
          title: t.title,
          hasTime: t.hasTime,
          time: t.time,
        );
        await db.insert('challenge_tasks', task.toMap());
        _tasks.add(task);
      }
    }
    notifyListeners();
  }

  Future<void> toggleTaskDone(String taskId, DateTime date) async {
    final key = dateKey(date);
    final db = await DatabaseHelper.instance.database;
    final existingIndex =
        _logs.indexWhere((l) => l.taskId == taskId && l.date == key);

    if (existingIndex == -1) {
      final log = ChallengeLog(id: _uuid.v4(), taskId: taskId, date: key, done: true);
      await db.insert('challenge_logs', log.toMap());
      _logs.add(log);
    } else {
      final current = _logs[existingIndex];
      final updated = ChallengeLog(
          id: current.id, taskId: taskId, date: key, done: !current.done);
      await db.update('challenge_logs', updated.toMap(),
          where: 'id = ?', whereArgs: [current.id]);
      _logs[existingIndex] = updated;
    }
    notifyListeners();
  }

  Future<void> deleteChallenge(String id) async {
    final db = await DatabaseHelper.instance.database;
    final taskIds = _tasks.where((t) => t.challengeId == id).map((t) => t.id).toList();
    for (final taskId in taskIds) {
      await db.delete('challenge_logs', where: 'taskId = ?', whereArgs: [taskId]);
    }
    await db.delete('challenge_tasks', where: 'challengeId = ?', whereArgs: [id]);
    await db.delete('challenges', where: 'id = ?', whereArgs: [id]);
    _logs.removeWhere((l) => taskIds.contains(l.taskId));
    _tasks.removeWhere((t) => t.challengeId == id);
    _challenges.removeWhere((c) => c.id == id);
    notifyListeners();
  }
}
