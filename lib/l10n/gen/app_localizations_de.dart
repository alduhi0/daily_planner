// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Mein Plan';

  @override
  String get navSchedule => 'Zeitplan';

  @override
  String get navToday => 'Heute';

  @override
  String get navCalendar => 'Kalender';

  @override
  String get navHabits => 'Gewohnheiten';

  @override
  String get navChallenges => 'Challenges';

  @override
  String get navStats => 'Statistik';

  @override
  String get save => 'Speichern';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get delete => 'Löschen';

  @override
  String get add => 'Hinzufügen';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get optionalSuffix => '(optional)';

  @override
  String get todayButton => 'Heute';

  @override
  String doneOfTotal(int done, int total) {
    return '$done von $total erledigt';
  }

  @override
  String get nothingPlannedToday => 'Für heute ist nichts geplant';

  @override
  String get planSectionLabel => 'Plan';

  @override
  String get habitsSectionLabel => 'Gewohnheiten';

  @override
  String get addItemTitle => 'Neuen Eintrag hinzufügen';

  @override
  String get titleFieldLabel => 'Titel';

  @override
  String get notesFieldLabel => 'Notizen (optional)';

  @override
  String get startTimeLabel => 'Startzeit';

  @override
  String get endTimeLabel => 'Endzeit';

  @override
  String get typeWork => 'Arbeit';

  @override
  String get typeAppointment => 'Termin';

  @override
  String get typeTask => 'Aufgabe';

  @override
  String get scheduleConfirmed => 'Erinnerung geplant ✓';

  @override
  String get scheduleSkippedPastTime =>
      'Nicht geplant: die Zeit ist bereits vorbei';

  @override
  String get scheduleSkippedDisabled =>
      'Benachrichtigungen sind in den Einstellungen deaktiviert';

  @override
  String get scheduleError => 'Erinnerung konnte nicht geplant werden';

  @override
  String get calendarTitle => 'Kalender';

  @override
  String get nothingThisDay => 'Nichts an diesem Tag';

  @override
  String get habitsTitle => 'Gewohnheiten';

  @override
  String get noHabitsYet => 'Noch keine Gewohnheiten, füge eine hinzu';

  @override
  String get newHabitTitle => 'Neue Gewohnheit';

  @override
  String get editHabitTitle => 'Gewohnheit bearbeiten';

  @override
  String get notifyForThisHabit => 'Für diese Gewohnheit erinnern';

  @override
  String get archivedHabitsTitle => 'Archiv';

  @override
  String get noArchivedHabits => 'Keine archivierten Gewohnheiten';

  @override
  String get restore => 'Wiederherstellen';

  @override
  String get deletePermanently => 'Endgültig löschen';

  @override
  String get habitNameLabel => 'Name der Gewohnheit';

  @override
  String get daysEmptyMeansEveryDay => 'Tage (leer = jeden Tag)';

  @override
  String get everyDay => 'Jeden Tag';

  @override
  String get reminderTimeOptional => 'Erinnerungszeit (optional)';

  @override
  String get archiveHabitTitle => 'Gewohnheit entfernen?';

  @override
  String archiveHabitConfirm(String name) {
    return '\"$name\" archivieren?';
  }

  @override
  String get archive => 'Archivieren';

  @override
  String get days7Suffix => '7 Tage';

  @override
  String get weekday1Short => 'Mo';

  @override
  String get weekday2Short => 'Di';

  @override
  String get weekday3Short => 'Mi';

  @override
  String get weekday4Short => 'Do';

  @override
  String get weekday5Short => 'Fr';

  @override
  String get weekday6Short => 'Sa';

  @override
  String get weekday7Short => 'So';

  @override
  String get statsTitle => 'Statistik';

  @override
  String get statToday => 'Heute';

  @override
  String get statThisWeek => 'Diese Woche';

  @override
  String get noPlanned => 'Nichts geplant';

  @override
  String percentCompleted(int percent) {
    return '$percent% erledigt';
  }

  @override
  String get last7Days => 'Letzte 7 Tage';

  @override
  String get legendPlanned => 'Geplant';

  @override
  String get legendDone => 'Erledigt';

  @override
  String get chartTypeBar => 'Balken';

  @override
  String get chartTypePie => 'Kreis';

  @override
  String get chartTypeLine => 'Linie';

  @override
  String get todayBreakdownLabel => 'Heutige Aufteilung';

  @override
  String get completionTrendLabel => 'Erfüllungstrend';

  @override
  String get remainingLabel => 'Verbleibend';

  @override
  String itemDeleted(String title) {
    return '\"$title\" gelöscht';
  }

  @override
  String get undo => 'Rückgängig';

  @override
  String get backupSectionTitle => 'Sicherung';

  @override
  String get backupButton => 'Sicherung speichern';

  @override
  String get backupHint =>
      'Speichert alle Daten in einer Datei, die du in Drive hochladen kannst';

  @override
  String get restoreButton => 'Aus Sicherung wiederherstellen';

  @override
  String get restoreHint =>
      'Ersetzt alle aktuellen Daten durch den Inhalt der Datei';

  @override
  String backupDone(int count) {
    return 'Sicherung erstellt ($count Einträge)';
  }

  @override
  String restoreDone(int count) {
    return 'Wiederhergestellt ($count Einträge)';
  }

  @override
  String get restoreCancelled => 'Wiederherstellung abgebrochen';

  @override
  String get restoreConfirmTitle => 'Alle Daten ersetzen?';

  @override
  String get restoreConfirmBody =>
      'Alle aktuellen Daten werden gelöscht und durch den Inhalt der Datei ersetzt. Das kann nicht rückgängig gemacht werden.';

  @override
  String backupFailed(String error) {
    return 'Vorgang fehlgeschlagen: $error';
  }

  @override
  String get statsReportTitle => 'Statistikbericht';

  @override
  String get statsReportButton => 'Statistik-Bericht und Druck';

  @override
  String get periodLabel => 'Zeitraum';

  @override
  String get periodWeek => 'Woche';

  @override
  String get periodMonth => 'Monat';

  @override
  String get periodCustom => 'Benutzerdefiniert';

  @override
  String get printButton => 'Drucken';

  @override
  String get shareButton => 'Teilen';

  @override
  String get myPlanButton => 'Mein Plan';

  @override
  String get planDraftsTitle => 'Mein Plan';

  @override
  String get noPlanDraftsYet => 'Noch keine Pläne, erstelle einen';

  @override
  String get newPlanDraftTitle => 'Neuer Plan';

  @override
  String get planNameLabel => 'Planname';

  @override
  String get planDaysLabel => 'Dauer (Tage)';

  @override
  String get planItemsLabel => 'Planpunkte';

  @override
  String get addPlanItemLabel => 'Punkt hinzufügen';

  @override
  String get planItemTitleLabel => 'Name des Punkts';

  @override
  String get planItemGoalLabel => 'Ziel (optional)';

  @override
  String get resultUnset => 'Nicht bewertet';

  @override
  String get resultAchieved => 'Erreicht';

  @override
  String get resultNotAchieved => 'Nicht erreicht';

  @override
  String get planCompletionLabel => 'Erfüllungsgrad des Plans';

  @override
  String get deletePlanDraftTitle => 'Plan löschen?';

  @override
  String deletePlanDraftConfirm(String name) {
    return '\"$name\" endgültig löschen?';
  }

  @override
  String get challengesTitle => 'Challenges';

  @override
  String get noChallengesYet => 'Noch keine Challenges, starte eine';

  @override
  String get newChallengeTitle => 'Neue Challenge';

  @override
  String get challengeNameLabel => 'Name der Challenge';

  @override
  String get challengeDaysLabel => 'Anzahl der Tage';

  @override
  String get challengeTasksLabel => 'Aufgaben';

  @override
  String get addTaskLabel => 'Aufgabe hinzufügen';

  @override
  String get taskNameLabel => 'Aufgabenname';

  @override
  String get taskHasTimeLabel => 'Diese Aufgabe hat eine feste Uhrzeit';

  @override
  String dayOfLabel(int current, int total) {
    return 'Tag $current von $total';
  }

  @override
  String get challengeCompleted => 'Challenge abgeschlossen! 🎉';

  @override
  String get deleteChallengeTitle => 'Challenge löschen?';

  @override
  String deleteChallengeConfirm(String name) {
    return '\"$name\" endgültig löschen?';
  }

  @override
  String get navGym => 'Fitness';

  @override
  String get gymTitle => 'Fitness';

  @override
  String get noExercisesYet => 'Noch keine Übungen, füge eine hinzu';

  @override
  String get newExerciseTitle => 'Neue Übung';

  @override
  String get editExerciseTitle => 'Übungsname bearbeiten';

  @override
  String get exerciseNameLabel => 'Name der Übung';

  @override
  String get startSessionLabel => 'Neue Einheit starten';

  @override
  String get setLabel => 'Satz';

  @override
  String get addSetLabel => 'Satz hinzufügen';

  @override
  String get repsLabel => 'Wiederholungen';

  @override
  String get weightLabel => 'Gewicht (kg)';

  @override
  String get toFailureLabel => 'Muskelversagen erreicht';

  @override
  String get sessionSavedTitle => 'Zusammenfassung';

  @override
  String get totalVolumeLabel => 'Gesamtvolumen';

  @override
  String get bestSetLabel => 'Bester Satz';

  @override
  String get noSessionsYet => 'Noch keine Einheiten für diese Übung';

  @override
  String get deleteExerciseTitle => 'Übung löschen?';

  @override
  String deleteExerciseConfirm(String name) {
    return '\"$name\" und den gesamten Verlauf löschen?';
  }

  @override
  String sessionsCountLabel(int count) {
    return '$count Einheiten';
  }

  @override
  String weightValue(String value) {
    return '$value kg';
  }

  @override
  String planDraftSummary(int days, int items) {
    return '$days Tage • $items Punkte';
  }

  @override
  String get bestWeightLabel => 'Bestes Gewicht';

  @override
  String get vsLastSession => 'vs. letzte Einheit';

  @override
  String get noComparison => 'Deine erste Einheit — weiter so!';

  @override
  String get saveSession => 'Einheit speichern';

  @override
  String get exportTitle => 'Trainingsprotokoll exportieren';

  @override
  String get exportExerciseLabel => 'Übung';

  @override
  String get allExercises => 'Alle Übungen';

  @override
  String get exportFromLabel => 'Von Datum';

  @override
  String get exportToLabel => 'Bis Datum';

  @override
  String get exportFormatLabel => 'Format';

  @override
  String get formatMarkdown => 'Markdown (.md)';

  @override
  String get formatPdf => 'PDF';

  @override
  String get exportButton => 'Exportieren';

  @override
  String get exportNoData => 'Keine Daten in diesem Zeitraum';

  @override
  String get pickDateRange => 'Zeitraum wählen';

  @override
  String get exportPreviewTitle => 'Inhaltsvorschau';

  @override
  String exportPreviewInfo(int count) {
    return 'Ausgewählte Übungen: $count';
  }

  @override
  String get continueLabel => 'Weiter und teilen';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get profileSection => 'Profil';

  @override
  String get nameLabel => 'Name';

  @override
  String get namePlaceholder => 'Gib deinen Namen ein';

  @override
  String get languageSection => 'Sprache';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get appearanceSection => 'Erscheinungsbild';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get colorThemeSection => 'App-Farbe';

  @override
  String get colorTeal => 'Türkis';

  @override
  String get colorIndigo => 'Indigo';

  @override
  String get colorPurple => 'Lila';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorRose => 'Rosa';

  @override
  String get colorGreen => 'Grün';

  @override
  String get notificationsSection => 'Benachrichtigungen';

  @override
  String get notificationsEnabled =>
      'Erinnerungen für Aufgaben und Gewohnheiten aktivieren';

  @override
  String get testNotificationButton => 'Testbenachrichtigung jetzt senden';

  @override
  String get testNotificationTitle => 'Testbenachrichtigung 🔔';

  @override
  String get testNotificationBody =>
      'Wenn du das siehst, funktionieren Benachrichtigungen';

  @override
  String get notificationStatusLabel =>
      'Berechtigungsstatus für Benachrichtigungen';

  @override
  String get notifStatusGranted => 'Erteilt ✓';

  @override
  String get notifStatusDenied => 'Verweigert ✗ — zum Erlauben tippen';

  @override
  String get notifStatusPermanentlyDenied =>
      'Dauerhaft verweigert — Einstellungen manuell öffnen';

  @override
  String get notifStatusUnknown => 'Unbekannt';

  @override
  String get openNotificationSettings =>
      'App-Benachrichtigungseinstellungen öffnen';

  @override
  String get testNotificationSent =>
      'Gesendet — prüfe jetzt deine Benachrichtigungen';

  @override
  String testNotificationFailed(String error) {
    return 'Senden fehlgeschlagen: $error';
  }

  @override
  String get batteryOptimizationLabel => 'App von Akku-Optimierung ausnehmen';

  @override
  String get batteryOptimizationHint =>
      'Wichtig, damit geplante Erinnerungen pünktlich ankommen';

  @override
  String get batteryOptimizationGranted => 'Ausgenommen ✓';

  @override
  String get batteryOptimizationNotGranted =>
      'Nicht ausgenommen — zum Erlauben tippen';

  @override
  String get batteryOptimizationOemHint =>
      'Bei Xiaomi/Samsung/Huawei usw.: prüfe zusätzlich die Akku-Einstellungen des Telefons (Autostart / keine Einschränkungen für diese App)';

  @override
  String get pendingRemindersLabel => 'Aktuell geplante Erinnerungen';

  @override
  String pendingRemindersCount(int count) {
    return '$count Erinnerungen im System registriert';
  }

  @override
  String get aboutSection => 'Über die App';

  @override
  String get appVersion => 'Version';
}
