import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../db/database_helper.dart';
import '../models/exercise.dart';
import '../models/workout_session.dart';
import '../models/workout_set.dart';

class GymProvider extends ChangeNotifier {
  final _uuid = const Uuid();
  List<Exercise> _exercises = [];
  List<WorkoutSession> _sessions = [];
  List<WorkoutSet> _sets = [];

  List<Exercise> get exercises => _exercises.where((e) => !e.archived).toList()
    ..sort((a, b) => a.name.compareTo(b.name));

  List<WorkoutSession> sessionsFor(String exerciseId) {
    final list =
        _sessions.where((s) => s.exerciseId == exerciseId).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  List<WorkoutSet> setsFor(String sessionId) {
    final list = _sets.where((s) => s.sessionId == sessionId).toList();
    list.sort((a, b) => a.setNumber.compareTo(b.setNumber));
    return list;
  }

  WorkoutSession? lastSessionBefore(String exerciseId, {String? excludingSessionId}) {
    final list = sessionsFor(exerciseId)
        .where((s) => s.id != excludingSessionId)
        .toList();
    return list.isEmpty ? null : list.first;
  }

  double sessionVolume(String sessionId) {
    return setsFor(sessionId).fold<double>(0, (sum, s) => sum + (s.reps * s.weight));
  }

  double? sessionBestWeight(String sessionId) {
    final sets = setsFor(sessionId);
    if (sets.isEmpty) return null;
    return sets.map((s) => s.weight).reduce((a, b) => a > b ? a : b);
  }

  double? bestWeightEver(String exerciseId) {
    final sessions = sessionsFor(exerciseId);
    double? best;
    for (final s in sessions) {
      final w = sessionBestWeight(s.id);
      if (w != null && (best == null || w > best)) best = w;
    }
    return best;
  }

  static String dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Future<void> load() async {
    final db = await DatabaseHelper.instance.database;
    final exerciseRows = await db.query('exercises');
    final sessionRows = await db.query('workout_sessions');
    final setRows = await db.query('workout_sets');
    _exercises = exerciseRows.map((r) => Exercise.fromMap(r)).toList();
    _sessions = sessionRows.map((r) => WorkoutSession.fromMap(r)).toList();
    _sets = setRows.map((r) => WorkoutSet.fromMap(r)).toList();
    notifyListeners();
  }

  Future<Exercise> addExercise(String name) async {
    final exercise = Exercise(
      id: _uuid.v4(),
      name: name,
      createdAt: DateTime.now().toIso8601String(),
    );
    final db = await DatabaseHelper.instance.database;
    await db.insert('exercises', exercise.toMap());
    _exercises.add(exercise);
    notifyListeners();
    return exercise;
  }

  Future<void> renameExercise(String id, String name) async {
    final index = _exercises.indexWhere((e) => e.id == id);
    if (index == -1) return;
    final updated = Exercise(
      id: id,
      name: name,
      createdAt: _exercises[index].createdAt,
      archived: _exercises[index].archived,
    );
    final db = await DatabaseHelper.instance.database;
    await db.update('exercises', updated.toMap(), where: 'id = ?', whereArgs: [id]);
    _exercises[index] = updated;
    notifyListeners();
  }

  Future<void> deleteExercise(String id) async {
    final db = await DatabaseHelper.instance.database;
    final sessionIds =
        _sessions.where((s) => s.exerciseId == id).map((s) => s.id).toList();
    for (final sessionId in sessionIds) {
      await db.delete('workout_sets', where: 'sessionId = ?', whereArgs: [sessionId]);
    }
    await db.delete('workout_sessions', where: 'exerciseId = ?', whereArgs: [id]);
    await db.delete('exercises', where: 'id = ?', whereArgs: [id]);
    _sets.removeWhere((s) => sessionIds.contains(s.sessionId));
    _sessions.removeWhere((s) => s.exerciseId == id);
    _exercises.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  Future<WorkoutSession> addSession({
    required String exerciseId,
    required DateTime date,
    required List<({int reps, double weight, bool toFailure})> sets,
  }) async {
    final session = WorkoutSession(
      id: _uuid.v4(),
      exerciseId: exerciseId,
      date: dateKey(date),
      createdAt: DateTime.now().toIso8601String(),
    );
    final db = await DatabaseHelper.instance.database;
    await db.insert('workout_sessions', session.toMap());
    _sessions.add(session);

    var setNumber = 1;
    for (final s in sets) {
      final set = WorkoutSet(
        id: _uuid.v4(),
        sessionId: session.id,
        setNumber: setNumber++,
        reps: s.reps,
        weight: s.weight,
        toFailure: s.toFailure,
      );
      await db.insert('workout_sets', set.toMap());
      _sets.add(set);
    }
    notifyListeners();
    return session;
  }

  Future<void> updateSessionSets(
    String sessionId,
    List<({int reps, double weight, bool toFailure})> sets,
  ) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('workout_sets', where: 'sessionId = ?', whereArgs: [sessionId]);
    _sets.removeWhere((s) => s.sessionId == sessionId);

    var setNumber = 1;
    for (final s in sets) {
      final set = WorkoutSet(
        id: _uuid.v4(),
        sessionId: sessionId,
        setNumber: setNumber++,
        reps: s.reps,
        weight: s.weight,
        toFailure: s.toFailure,
      );
      await db.insert('workout_sets', set.toMap());
      _sets.add(set);
    }
    notifyListeners();
  }

  Future<void> deleteSession(String sessionId) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('workout_sets', where: 'sessionId = ?', whereArgs: [sessionId]);
    await db.delete('workout_sessions', where: 'id = ?', whereArgs: [sessionId]);
    _sets.removeWhere((s) => s.sessionId == sessionId);
    _sessions.removeWhere((s) => s.id == sessionId);
    notifyListeners();
  }
}
