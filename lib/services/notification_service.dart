import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/habit.dart';
import '../models/plan_item.dart';

enum ScheduleResult { scheduled, noTime, pastTime, disabled, unsupported, error }

class NotificationService {
  NotificationService._internal();
  static final NotificationService instance = NotificationService._internal();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  bool enabled = true;

  /// The notification plugin has no web implementation, so in the browser every
  /// call here is a no-op.
  static const bool isSupported = !kIsWeb;

  static const _planChannel = AndroidNotificationDetails(
    'plan_items',
    'المهام والمواعيد',
    channelDescription: 'تذكيرات المهام والمواعيد المجدولة',
    importance: Importance.high,
    priority: Priority.high,
  );

  static const _habitChannel = AndroidNotificationDetails(
    'habits',
    'العادات',
    channelDescription: 'تذكيرات العادات اليومية',
    importance: Importance.high,
    priority: Priority.high,
  );

  static const _nudgeChannel = AndroidNotificationDetails(
    'nudges',
    'ماذا بعد',
    channelDescription: 'اقتراح المهمة التالية بعد إنجاز مهمة',
    importance: Importance.defaultImportance,
    priority: Priority.defaultPriority,
  );

  Future<void> init() async {
    if (!isSupported || _initialized) return;
    tz_data.initializeTimeZones();
    try {
      final deviceTimeZone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(deviceTimeZone));
    } catch (e) {
      debugPrint('Failed to detect device timezone, defaulting to UTC: $e');
    }

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _plugin.initialize(initSettings);
    _initialized = true;
  }

  Future<void> requestPermission() async {
    if (!isSupported) return;
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
    await android?.requestExactAlarmsPermission();
  }

  Future<bool> areNotificationsEnabledOnDevice() async {
    if (!isSupported) return false;
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return await android?.areNotificationsEnabled() ?? true;
  }

  /// How many reminders are currently registered with the OS. Lets the user
  /// confirm scheduling actually persisted rather than trusting a success toast.
  Future<int> pendingCount() async {
    if (!isSupported) return 0;
    final pending = await _plugin.pendingNotificationRequests();
    return pending.length;
  }

  /// Fires an immediate notification, useful to verify delivery works at all
  /// (isolating OS-level permission issues from scheduling issues).
  Future<void> showTestNotification(String title, String body) async {
    if (!isSupported) return;
    await _plugin.show(
      999995,
      title,
      body,
      const NotificationDetails(android: _nudgeChannel),
    );
  }

  int _planItemNotifId(String itemId) => itemId.hashCode & 0x7fffffff;
  int _habitNotifId(String habitId, int weekday) =>
      (habitId.hashCode & 0x7fffff) * 10 + weekday;

  /// Schedules a reminder for [item] and reports what actually happened, so
  /// callers can surface it to the user instead of failing silently.
  Future<ScheduleResult> scheduleForPlanItem(PlanItem item) async {
    if (!isSupported) return ScheduleResult.unsupported;
    await cancelForPlanItem(item.id);
    if (!enabled) return ScheduleResult.disabled;
    if (item.startTime == null) return ScheduleResult.noTime;
    if (item.isDone) return ScheduleResult.disabled;

    final parts = item.date.split('-').map(int.parse).toList();
    final timeParts = item.startTime!.split(':').map(int.parse).toList();
    final scheduled = tz.TZDateTime(
      tz.local,
      parts[0],
      parts[1],
      parts[2],
      timeParts[0],
      timeParts[1],
    );
    if (scheduled.isBefore(tz.TZDateTime.now(tz.local))) {
      return ScheduleResult.pastTime;
    }

    try {
      await _plugin.zonedSchedule(
        _planItemNotifId(item.id),
        item.title,
        _planNotificationBody(item),
        scheduled,
        const NotificationDetails(android: _planChannel),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
      return ScheduleResult.scheduled;
    } catch (e) {
      debugPrint('Failed to schedule notification for ${item.id}: $e');
      return ScheduleResult.error;
    }
  }

  String _planNotificationBody(PlanItem item) {
    switch (item.type) {
      case PlanItemType.work:
        return 'حان وقت الدوام';
      case PlanItemType.appointment:
        return 'موعدك الآن';
      case PlanItemType.task:
        return 'وقت إنجاز هذه المهمة';
    }
  }

  Future<void> cancelForPlanItem(String itemId) async {
    if (!isSupported) return;
    await _plugin.cancel(_planItemNotifId(itemId));
  }

  Future<ScheduleResult> scheduleForHabit(Habit habit) async {
    if (!isSupported) return ScheduleResult.unsupported;
    await cancelForHabit(habit.id);
    if (!enabled) return ScheduleResult.disabled;
    if (habit.reminderTime == null) return ScheduleResult.noTime;
    if (habit.archived) return ScheduleResult.disabled;

    final timeParts = habit.reminderTime!.split(':').map(int.parse).toList();
    final weekdays = habit.weekdays.isEmpty ? [1, 2, 3, 4, 5, 6, 7] : habit.weekdays;

    var anyScheduled = false;
    var anyError = false;
    for (final weekday in weekdays) {
      final next = _nextInstanceOfWeekdayTime(weekday, timeParts[0], timeParts[1]);
      try {
        await _plugin.zonedSchedule(
          _habitNotifId(habit.id, weekday),
          habit.name,
          'وقت عادتك اليومية',
          next,
          const NotificationDetails(android: _habitChannel),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        );
        anyScheduled = true;
      } catch (e) {
        anyError = true;
        debugPrint('Failed to schedule habit notification for ${habit.id}: $e');
      }
    }
    if (anyScheduled) return ScheduleResult.scheduled;
    return anyError ? ScheduleResult.error : ScheduleResult.noTime;
  }

  tz.TZDateTime _nextInstanceOfWeekdayTime(int weekday, int hour, int minute) {
    var scheduled = tz.TZDateTime.now(tz.local);
    scheduled = tz.TZDateTime(
        tz.local, scheduled.year, scheduled.month, scheduled.day, hour, minute);
    while (scheduled.weekday != weekday || scheduled.isBefore(tz.TZDateTime.now(tz.local))) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  Future<void> cancelForHabit(String habitId) async {
    if (!isSupported) return;
    for (var weekday = 1; weekday <= 7; weekday++) {
      await _plugin.cancel(_habitNotifId(habitId, weekday));
    }
  }

  /// Immediately notify the user what their next planned item is.
  Future<void> showNextUpNudge({required String title, required String body}) async {
    if (!isSupported || !enabled) return;
    await _plugin.show(
      999999,
      title,
      body,
      const NotificationDetails(android: _nudgeChannel),
    );
  }

  static const _dailyReminderTexts = {
    'ar': (
      morningTitle: 'خطط ليومك ☀️',
      morningBody: 'افتح التطبيق وراجع مهامك وعاداتك لهذا اليوم',
      eveningTitle: 'كيف كان يومك؟ 🌙',
      eveningBody: 'راجع تقدمك اليوم قبل ما تنام',
    ),
    'en': (
      morningTitle: 'Plan your day ☀️',
      morningBody: 'Open the app and check today\'s tasks and habits',
      eveningTitle: 'How was your day? 🌙',
      eveningBody: 'Review today\'s progress before you sleep',
    ),
    'de': (
      morningTitle: 'Plane deinen Tag ☀️',
      morningBody: 'Öffne die App und sieh dir deine heutigen Aufgaben an',
      eveningTitle: 'Wie war dein Tag? 🌙',
      eveningBody: 'Überprüfe deinen heutigen Fortschritt',
    ),
  };

  /// Recurring daily nudges: a morning planning prompt and an evening
  /// review prompt, so the app proactively pulls the user back in.
  Future<void> scheduleDailyReminders(String localeCode) async {
    if (!isSupported || !enabled) return;
    final texts = _dailyReminderTexts[localeCode] ?? _dailyReminderTexts['ar']!;

    try {
      await _plugin.zonedSchedule(
        999997,
        texts.morningTitle,
        texts.morningBody,
        _nextInstanceOfTime(8, 0),
        const NotificationDetails(android: _nudgeChannel),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      await _plugin.zonedSchedule(
        999998,
        texts.eveningTitle,
        texts.eveningBody,
        _nextInstanceOfTime(21, 0),
        const NotificationDetails(android: _nudgeChannel),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      debugPrint('Failed to schedule daily reminders: $e');
    }
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) scheduled = scheduled.add(const Duration(days: 1));
    return scheduled;
  }
}
