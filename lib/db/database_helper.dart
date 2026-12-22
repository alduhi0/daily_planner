import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'demo_data.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  Database? _db;

  /// Language of the sample data in the web demo.
  String demoLanguageCode = 'en';

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'daily_planner.db');
    return openDatabase(
      path,
      version: 3,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE plan_items (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        notes TEXT,
        type TEXT NOT NULL,
        date TEXT NOT NULL,
        startTime TEXT,
        endTime TEXT,
        isDone INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_plan_items_date ON plan_items(date)');

    await db.execute('''
      CREATE TABLE habits (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        notes TEXT,
        weekdays TEXT,
        reminderTime TEXT,
        notificationsEnabled INTEGER NOT NULL DEFAULT 1,
        archived INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE habit_logs (
        id TEXT PRIMARY KEY,
        habitId TEXT NOT NULL,
        date TEXT NOT NULL,
        done INTEGER NOT NULL DEFAULT 0,
        UNIQUE(habitId, date)
      )
    ''');
    await db.execute('CREATE INDEX idx_habit_logs_date ON habit_logs(date)');

    await _createChallengeTables(db);
    await _createGymTables(db);
    await _createPlanDraftTables(db);

    // The web build is a public demo, so first-time visitors get sample data.
    // Never seed on devices, where the database holds the user's real data.
    if (kIsWeb) await insertDemoData(db, demoLanguageCode);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createChallengeTables(db);
    }
    if (oldVersion < 3) {
      await db.execute(
          'ALTER TABLE habits ADD COLUMN notificationsEnabled INTEGER NOT NULL DEFAULT 1');
      await _createGymTables(db);
      await _createPlanDraftTables(db);
    }
  }

  Future<void> _createChallengeTables(Database db) async {
    await db.execute('''
      CREATE TABLE challenges (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        totalDays INTEGER NOT NULL,
        startDate TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        archived INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE challenge_tasks (
        id TEXT PRIMARY KEY,
        challengeId TEXT NOT NULL,
        title TEXT NOT NULL,
        hasTime INTEGER NOT NULL DEFAULT 0,
        time TEXT
      )
    ''');
    await db.execute(
        'CREATE INDEX idx_challenge_tasks_challenge ON challenge_tasks(challengeId)');

    await db.execute('''
      CREATE TABLE challenge_logs (
        id TEXT PRIMARY KEY,
        taskId TEXT NOT NULL,
        date TEXT NOT NULL,
        done INTEGER NOT NULL DEFAULT 0,
        UNIQUE(taskId, date)
      )
    ''');
    await db.execute(
        'CREATE INDEX idx_challenge_logs_date ON challenge_logs(date)');
  }

  Future<void> _createGymTables(Database db) async {
    await db.execute('''
      CREATE TABLE exercises (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        archived INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE workout_sessions (
        id TEXT PRIMARY KEY,
        exerciseId TEXT NOT NULL,
        date TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');
    await db.execute(
        'CREATE INDEX idx_workout_sessions_exercise ON workout_sessions(exerciseId)');

    await db.execute('''
      CREATE TABLE workout_sets (
        id TEXT PRIMARY KEY,
        sessionId TEXT NOT NULL,
        setNumber INTEGER NOT NULL,
        reps INTEGER NOT NULL,
        weight REAL NOT NULL,
        toFailure INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute(
        'CREATE INDEX idx_workout_sets_session ON workout_sets(sessionId)');
  }

  Future<void> _createPlanDraftTables(Database db) async {
    await db.execute('''
      CREATE TABLE plan_drafts (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        days INTEGER NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE plan_draft_items (
        id TEXT PRIMARY KEY,
        draftId TEXT NOT NULL,
        title TEXT NOT NULL,
        goal TEXT,
        result TEXT NOT NULL DEFAULT 'unset'
      )
    ''');
    await db.execute(
        'CREATE INDEX idx_plan_draft_items_draft ON plan_draft_items(draftId)');
  }
}
