import 'package:sqflite/sqflite.dart';

import '../models/challenge.dart';
import '../models/challenge_log.dart';
import '../models/exercise.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';
import '../models/plan_draft.dart';
import '../models/plan_item.dart';
import '../models/workout_session.dart';
import '../models/workout_set.dart';

/// Fills an empty database with fictional sample data for the web demo, with
/// dates relative to today so that the charts and streaks have content.
Future<void> insertDemoData(DatabaseExecutor db, String languageCode) async {
  final text = _texts[languageCode] ?? _texts['en']!;
  final now = DateTime.now();
  final createdAt = now.toIso8601String();
  final batch = db.batch();

  // Calendar arithmetic, so a daylight-saving change cannot skip a day.
  String day(int offset) {
    final d = DateTime(now.year, now.month, now.day + offset);
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  const plan = [
    (type: PlanItemType.work, start: '09:00', end: '13:00'),
    (type: PlanItemType.appointment, start: '14:30', end: '15:00'),
    (type: PlanItemType.task, start: '16:00', end: '17:00'),
    (type: PlanItemType.task, start: '18:30', end: null),
  ];
  for (var offset = -6; offset <= 2; offset++) {
    for (var i = 0; i < plan.length; i++) {
      batch.insert(
        'plan_items',
        PlanItem(
          id: 'demo-plan-$offset-$i',
          title: text.plan[i],
          type: plan[i].type,
          date: day(offset),
          startTime: plan[i].start,
          endTime: plan[i].end,
          isDone: offset < 0 ? (offset + i) % 4 != 0 : offset == 0 && i < 2,
          createdAt: createdAt,
        ).toMap(),
      );
    }
  }

  for (var i = 0; i < text.habits.length; i++) {
    batch.insert(
      'habits',
      Habit(
        id: 'demo-habit-$i',
        name: text.habits[i],
        createdAt: createdAt,
      ).toMap(),
    );
    for (var offset = -13; offset <= 0; offset++) {
      if ((offset + i) % (i + 4) == 0) continue;
      batch.insert(
        'habit_logs',
        HabitLog(
          id: 'demo-habit-log-$i-$offset',
          habitId: 'demo-habit-$i',
          date: day(offset),
          done: true,
        ).toMap(),
      );
    }
  }

  batch.insert(
    'challenges',
    Challenge(
      id: 'demo-challenge',
      name: text.challenge,
      totalDays: 30,
      startDate: day(-9),
      createdAt: createdAt,
    ).toMap(),
  );
  for (var i = 0; i < text.challengeTasks.length; i++) {
    batch.insert(
      'challenge_tasks',
      ChallengeTask(
        id: 'demo-challenge-task-$i',
        challengeId: 'demo-challenge',
        title: text.challengeTasks[i],
      ).toMap(),
    );
    for (var offset = -9; offset <= (i == 0 ? 0 : -1); offset++) {
      if (offset == -5 && i == 1) continue;
      batch.insert(
        'challenge_logs',
        ChallengeLog(
          id: 'demo-challenge-log-$i-$offset',
          taskId: 'demo-challenge-task-$i',
          date: day(offset),
          done: true,
        ).toMap(),
      );
    }
  }

  const startWeights = [60.0, 80.0];
  for (var i = 0; i < text.exercises.length; i++) {
    batch.insert(
      'exercises',
      Exercise(
        id: 'demo-exercise-$i',
        name: text.exercises[i],
        createdAt: createdAt,
      ).toMap(),
    );
    for (var s = 0; s < 4; s++) {
      final sessionId = 'demo-session-$i-$s';
      batch.insert(
        'workout_sessions',
        WorkoutSession(
          id: sessionId,
          exerciseId: 'demo-exercise-$i',
          date: day(-10 + s * 3 + i),
          createdAt: createdAt,
        ).toMap(),
      );
      for (var n = 1; n <= 3; n++) {
        batch.insert(
          'workout_sets',
          WorkoutSet(
            id: '$sessionId-set-$n',
            sessionId: sessionId,
            setNumber: n,
            reps: 11 - n,
            weight: startWeights[i] + s * 2.5,
            toFailure: n == 3,
          ).toMap(),
        );
      }
    }
  }

  batch.insert(
    'plan_drafts',
    PlanDraft(
      id: 'demo-draft',
      name: text.draft,
      days: 14,
      createdAt: createdAt,
    ).toMap(),
  );
  for (var i = 0; i < text.draftItems.length; i++) {
    batch.insert(
      'plan_draft_items',
      PlanDraftItem(
        id: 'demo-draft-item-$i',
        draftId: 'demo-draft',
        title: text.draftItems[i],
        result: i == 0 ? PlanItemResult.achieved : PlanItemResult.unset,
      ).toMap(),
    );
  }

  await batch.commit(noResult: true);
}

const _texts = {
  'en': (
    plan: ['Work shift', 'Team call', 'Study Flutter', 'Grocery shopping'],
    habits: ['Drink 2 liters of water', 'Read 10 pages', 'Morning walk'],
    challenge: '30 days of learning',
    challengeTasks: ['Watch one lesson', 'Practice for 30 minutes'],
    exercises: ['Bench press', 'Squat'],
    draft: 'Exam preparation',
    draftItems: ['Summarize chapter 1', 'Solve old exams', 'Final review'],
  ),
  'de': (
    plan: ['Arbeitsschicht', 'Teambesprechung', 'Flutter lernen', 'Einkaufen'],
    habits: ['2 Liter Wasser trinken', '10 Seiten lesen', 'Morgenspaziergang'],
    challenge: '30 Tage lernen',
    challengeTasks: ['Eine Lektion ansehen', '30 Minuten üben'],
    exercises: ['Bankdrücken', 'Kniebeugen'],
    draft: 'Prüfungsvorbereitung',
    draftItems: ['Kapitel 1 zusammenfassen', 'Altklausuren lösen', 'Wiederholung'],
  ),
  'ar': (
    plan: ['دوام', 'اجتماع الفريق', 'مذاكرة Flutter', 'شراء البقالة'],
    habits: ['شرب لترين ماء', 'قراءة 10 صفحات', 'مشي صباحي'],
    challenge: '30 يوم تعلّم',
    challengeTasks: ['مشاهدة درس', 'تطبيق 30 دقيقة'],
    exercises: ['ضغط الصدر', 'سكوات'],
    draft: 'التحضير للاختبار',
    draftItems: ['تلخيص الفصل الأول', 'حل اختبارات سابقة', 'مراجعة نهائية'],
  ),
};
