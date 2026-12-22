// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'My Plan';

  @override
  String get navSchedule => 'Schedule';

  @override
  String get navToday => 'Today';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navHabits => 'Habits';

  @override
  String get navChallenges => 'Challenges';

  @override
  String get navStats => 'Stats';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get add => 'Add';

  @override
  String get edit => 'Edit';

  @override
  String get optionalSuffix => '(optional)';

  @override
  String get todayButton => 'Today';

  @override
  String doneOfTotal(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get nothingPlannedToday => 'Nothing planned for this day';

  @override
  String get planSectionLabel => 'Plan';

  @override
  String get habitsSectionLabel => 'Habits';

  @override
  String get addItemTitle => 'Add new item';

  @override
  String get titleFieldLabel => 'Title';

  @override
  String get notesFieldLabel => 'Notes (optional)';

  @override
  String get startTimeLabel => 'Start time';

  @override
  String get endTimeLabel => 'End time';

  @override
  String get typeWork => 'Work';

  @override
  String get typeAppointment => 'Appointment';

  @override
  String get typeTask => 'Task';

  @override
  String get scheduleConfirmed => 'Reminder scheduled ✓';

  @override
  String get scheduleSkippedPastTime =>
      'Not scheduled: the time has already passed';

  @override
  String get scheduleSkippedDisabled =>
      'Notifications are disabled in Settings';

  @override
  String get scheduleError => 'Couldn\'t schedule the reminder';

  @override
  String get calendarTitle => 'Calendar';

  @override
  String get nothingThisDay => 'Nothing on this day';

  @override
  String get habitsTitle => 'Habits';

  @override
  String get noHabitsYet => 'No habits yet, add one';

  @override
  String get newHabitTitle => 'New habit';

  @override
  String get editHabitTitle => 'Edit habit';

  @override
  String get notifyForThisHabit => 'Remind me for this habit';

  @override
  String get archivedHabitsTitle => 'Archive';

  @override
  String get noArchivedHabits => 'No archived habits';

  @override
  String get restore => 'Restore';

  @override
  String get deletePermanently => 'Delete permanently';

  @override
  String get habitNameLabel => 'Habit name';

  @override
  String get daysEmptyMeansEveryDay => 'Days (empty = every day)';

  @override
  String get everyDay => 'Every day';

  @override
  String get reminderTimeOptional => 'Reminder time (optional)';

  @override
  String get archiveHabitTitle => 'Remove habit?';

  @override
  String archiveHabitConfirm(String name) {
    return 'Archive \"$name\"?';
  }

  @override
  String get archive => 'Archive';

  @override
  String get days7Suffix => '7 days';

  @override
  String get weekday1Short => 'Mon';

  @override
  String get weekday2Short => 'Tue';

  @override
  String get weekday3Short => 'Wed';

  @override
  String get weekday4Short => 'Thu';

  @override
  String get weekday5Short => 'Fri';

  @override
  String get weekday6Short => 'Sat';

  @override
  String get weekday7Short => 'Sun';

  @override
  String get statsTitle => 'Stats';

  @override
  String get statToday => 'Today';

  @override
  String get statThisWeek => 'This week';

  @override
  String get noPlanned => 'Nothing planned';

  @override
  String percentCompleted(int percent) {
    return '$percent% done';
  }

  @override
  String get last7Days => 'Last 7 days';

  @override
  String get legendPlanned => 'Planned';

  @override
  String get legendDone => 'Done';

  @override
  String get chartTypeBar => 'Bar';

  @override
  String get chartTypePie => 'Pie';

  @override
  String get chartTypeLine => 'Line';

  @override
  String get todayBreakdownLabel => 'Today\'s breakdown';

  @override
  String get completionTrendLabel => 'Completion trend';

  @override
  String get remainingLabel => 'Remaining';

  @override
  String itemDeleted(String title) {
    return 'Deleted \"$title\"';
  }

  @override
  String get undo => 'Undo';

  @override
  String get backupSectionTitle => 'Backup';

  @override
  String get backupButton => 'Save a backup';

  @override
  String get backupHint =>
      'Saves all your data to a file you can upload to Drive or send to yourself';

  @override
  String get restoreButton => 'Restore from a backup';

  @override
  String get restoreHint =>
      'Replaces all current data with the file\'s contents';

  @override
  String backupDone(int count) {
    return 'Backup created ($count records)';
  }

  @override
  String restoreDone(int count) {
    return 'Restored ($count records)';
  }

  @override
  String get restoreCancelled => 'Restore cancelled';

  @override
  String get restoreConfirmTitle => 'Replace all data?';

  @override
  String get restoreConfirmBody =>
      'All your current data will be deleted and replaced with the file\'s contents. This cannot be undone.';

  @override
  String backupFailed(String error) {
    return 'Operation failed: $error';
  }

  @override
  String get statsReportTitle => 'Statistics report';

  @override
  String get statsReportButton => 'Report and print statistics';

  @override
  String get periodLabel => 'Period';

  @override
  String get periodWeek => 'Week';

  @override
  String get periodMonth => 'Month';

  @override
  String get periodCustom => 'Custom';

  @override
  String get printButton => 'Print';

  @override
  String get shareButton => 'Share';

  @override
  String get myPlanButton => 'My Plan';

  @override
  String get planDraftsTitle => 'My Plan';

  @override
  String get noPlanDraftsYet => 'No plans yet, create one';

  @override
  String get newPlanDraftTitle => 'New plan';

  @override
  String get planNameLabel => 'Plan name';

  @override
  String get planDaysLabel => 'Duration (days)';

  @override
  String get planItemsLabel => 'Plan items';

  @override
  String get addPlanItemLabel => 'Add item';

  @override
  String get planItemTitleLabel => 'Item name';

  @override
  String get planItemGoalLabel => 'Goal (optional)';

  @override
  String get resultUnset => 'Not graded';

  @override
  String get resultAchieved => 'Achieved';

  @override
  String get resultNotAchieved => 'Not achieved';

  @override
  String get planCompletionLabel => 'Plan completion rate';

  @override
  String get deletePlanDraftTitle => 'Delete plan?';

  @override
  String deletePlanDraftConfirm(String name) {
    return 'Delete \"$name\" permanently?';
  }

  @override
  String get challengesTitle => 'Challenges';

  @override
  String get noChallengesYet => 'No challenges yet, start one';

  @override
  String get newChallengeTitle => 'New challenge';

  @override
  String get challengeNameLabel => 'Challenge name';

  @override
  String get challengeDaysLabel => 'Number of days';

  @override
  String get challengeTasksLabel => 'Tasks';

  @override
  String get addTaskLabel => 'Add task';

  @override
  String get taskNameLabel => 'Task name';

  @override
  String get taskHasTimeLabel => 'This task has a specific time';

  @override
  String dayOfLabel(int current, int total) {
    return 'Day $current of $total';
  }

  @override
  String get challengeCompleted => 'Challenge completed! 🎉';

  @override
  String get deleteChallengeTitle => 'Delete challenge?';

  @override
  String deleteChallengeConfirm(String name) {
    return 'Delete \"$name\" permanently?';
  }

  @override
  String get navGym => 'Gym';

  @override
  String get gymTitle => 'Gym';

  @override
  String get noExercisesYet => 'No exercises yet, add one';

  @override
  String get newExerciseTitle => 'New exercise';

  @override
  String get editExerciseTitle => 'Edit exercise name';

  @override
  String get exerciseNameLabel => 'Exercise name';

  @override
  String get startSessionLabel => 'Start new session';

  @override
  String get setLabel => 'Set';

  @override
  String get addSetLabel => 'Add set';

  @override
  String get repsLabel => 'Reps';

  @override
  String get weightLabel => 'Weight (kg)';

  @override
  String get toFailureLabel => 'Reached muscle failure';

  @override
  String get sessionSavedTitle => 'Session summary';

  @override
  String get totalVolumeLabel => 'Total volume';

  @override
  String get bestSetLabel => 'Best set';

  @override
  String get noSessionsYet => 'No sessions yet for this exercise';

  @override
  String get deleteExerciseTitle => 'Delete exercise?';

  @override
  String deleteExerciseConfirm(String name) {
    return 'Delete \"$name\" and all its history?';
  }

  @override
  String sessionsCountLabel(int count) {
    return '$count sessions';
  }

  @override
  String weightValue(String value) {
    return '$value kg';
  }

  @override
  String planDraftSummary(int days, int items) {
    return '$days days • $items items';
  }

  @override
  String get bestWeightLabel => 'Best weight';

  @override
  String get vsLastSession => 'vs. last session';

  @override
  String get noComparison => 'Your first session — keep going!';

  @override
  String get saveSession => 'Save session';

  @override
  String get exportTitle => 'Export workout log';

  @override
  String get exportExerciseLabel => 'Exercise';

  @override
  String get allExercises => 'All exercises';

  @override
  String get exportFromLabel => 'From date';

  @override
  String get exportToLabel => 'To date';

  @override
  String get exportFormatLabel => 'Format';

  @override
  String get formatMarkdown => 'Markdown (.md)';

  @override
  String get formatPdf => 'PDF';

  @override
  String get exportButton => 'Export';

  @override
  String get exportNoData => 'No data in this range';

  @override
  String get pickDateRange => 'Pick date range';

  @override
  String get exportPreviewTitle => 'Content preview';

  @override
  String exportPreviewInfo(int count) {
    return 'Exercises selected: $count';
  }

  @override
  String get continueLabel => 'Continue and share';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get profileSection => 'Profile';

  @override
  String get nameLabel => 'Name';

  @override
  String get namePlaceholder => 'Enter your name';

  @override
  String get languageSection => 'Language';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get appearanceSection => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get colorThemeSection => 'App color';

  @override
  String get colorTeal => 'Teal';

  @override
  String get colorIndigo => 'Indigo';

  @override
  String get colorPurple => 'Purple';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorRose => 'Rose';

  @override
  String get colorGreen => 'Green';

  @override
  String get notificationsSection => 'Notifications';

  @override
  String get notificationsEnabled => 'Enable task and habit reminders';

  @override
  String get testNotificationButton => 'Send test notification now';

  @override
  String get testNotificationTitle => 'Test notification 🔔';

  @override
  String get testNotificationBody =>
      'If you got this, notifications are working';

  @override
  String get notificationStatusLabel => 'Notification permission status';

  @override
  String get notifStatusGranted => 'Granted ✓';

  @override
  String get notifStatusDenied => 'Denied ✗ — tap to allow';

  @override
  String get notifStatusPermanentlyDenied =>
      'Permanently denied — open settings manually';

  @override
  String get notifStatusUnknown => 'Unknown';

  @override
  String get openNotificationSettings => 'Open app notification settings';

  @override
  String get testNotificationSent => 'Sent — check your notification shade now';

  @override
  String testNotificationFailed(String error) {
    return 'Failed to send: $error';
  }

  @override
  String get batteryOptimizationLabel => 'Exempt app from battery optimization';

  @override
  String get batteryOptimizationHint =>
      'Important so scheduled reminders actually fire on time';

  @override
  String get batteryOptimizationGranted => 'Exempted ✓';

  @override
  String get batteryOptimizationNotGranted => 'Not exempted — tap to allow';

  @override
  String get batteryOptimizationOemHint =>
      'On Xiaomi/Samsung/Huawei and similar phones: also check your phone\'s own battery settings (Autostart / No restrictions for this app)';

  @override
  String get pendingRemindersLabel => 'Currently scheduled reminders';

  @override
  String pendingRemindersCount(int count) {
    return '$count reminders registered with the system';
  }

  @override
  String get aboutSection => 'About';

  @override
  String get appVersion => 'Version';
}
