import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ar, this message translates to:
  /// **'خططي'**
  String get appTitle;

  /// No description provided for @navSchedule.
  ///
  /// In ar, this message translates to:
  /// **'جدولي'**
  String get navSchedule;

  /// No description provided for @navToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get navToday;

  /// No description provided for @navCalendar.
  ///
  /// In ar, this message translates to:
  /// **'التقويم'**
  String get navCalendar;

  /// No description provided for @navHabits.
  ///
  /// In ar, this message translates to:
  /// **'العادات'**
  String get navHabits;

  /// No description provided for @navChallenges.
  ///
  /// In ar, this message translates to:
  /// **'تحدي'**
  String get navChallenges;

  /// No description provided for @navStats.
  ///
  /// In ar, this message translates to:
  /// **'إحصائيات'**
  String get navStats;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get delete;

  /// No description provided for @add.
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get add;

  /// No description provided for @edit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get edit;

  /// No description provided for @optionalSuffix.
  ///
  /// In ar, this message translates to:
  /// **'(اختياري)'**
  String get optionalSuffix;

  /// No description provided for @todayButton.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get todayButton;

  /// No description provided for @doneOfTotal.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {total} مكتمل'**
  String doneOfTotal(int done, int total);

  /// No description provided for @nothingPlannedToday.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد شيء مخطط لهذا اليوم'**
  String get nothingPlannedToday;

  /// No description provided for @planSectionLabel.
  ///
  /// In ar, this message translates to:
  /// **'الخطة'**
  String get planSectionLabel;

  /// No description provided for @habitsSectionLabel.
  ///
  /// In ar, this message translates to:
  /// **'العادات'**
  String get habitsSectionLabel;

  /// No description provided for @addItemTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة عنصر جديد'**
  String get addItemTitle;

  /// No description provided for @titleFieldLabel.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get titleFieldLabel;

  /// No description provided for @notesFieldLabel.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات (اختياري)'**
  String get notesFieldLabel;

  /// No description provided for @startTimeLabel.
  ///
  /// In ar, this message translates to:
  /// **'وقت البداية'**
  String get startTimeLabel;

  /// No description provided for @endTimeLabel.
  ///
  /// In ar, this message translates to:
  /// **'وقت النهاية'**
  String get endTimeLabel;

  /// No description provided for @typeWork.
  ///
  /// In ar, this message translates to:
  /// **'دوام'**
  String get typeWork;

  /// No description provided for @typeAppointment.
  ///
  /// In ar, this message translates to:
  /// **'موعد'**
  String get typeAppointment;

  /// No description provided for @typeTask.
  ///
  /// In ar, this message translates to:
  /// **'مهمة'**
  String get typeTask;

  /// No description provided for @scheduleConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'تم جدولة التذكير ✓'**
  String get scheduleConfirmed;

  /// No description provided for @scheduleSkippedPastTime.
  ///
  /// In ar, this message translates to:
  /// **'لم تتم الجدولة: الوقت المحدد قد فات'**
  String get scheduleSkippedPastTime;

  /// No description provided for @scheduleSkippedDisabled.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات معطّلة من الإعدادات'**
  String get scheduleSkippedDisabled;

  /// No description provided for @scheduleError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّرت جدولة التذكير'**
  String get scheduleError;

  /// No description provided for @calendarTitle.
  ///
  /// In ar, this message translates to:
  /// **'التقويم'**
  String get calendarTitle;

  /// No description provided for @nothingThisDay.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد شيء في هذا اليوم'**
  String get nothingThisDay;

  /// No description provided for @habitsTitle.
  ///
  /// In ar, this message translates to:
  /// **'العادات'**
  String get habitsTitle;

  /// No description provided for @noHabitsYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد عادات بعد، أضف واحدة'**
  String get noHabitsYet;

  /// No description provided for @newHabitTitle.
  ///
  /// In ar, this message translates to:
  /// **'عادة جديدة'**
  String get newHabitTitle;

  /// No description provided for @editHabitTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل العادة'**
  String get editHabitTitle;

  /// No description provided for @notifyForThisHabit.
  ///
  /// In ar, this message translates to:
  /// **'تذكيرني بهذه العادة'**
  String get notifyForThisHabit;

  /// No description provided for @archivedHabitsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأرشيف'**
  String get archivedHabitsTitle;

  /// No description provided for @noArchivedHabits.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد عادات مؤرشفة'**
  String get noArchivedHabits;

  /// No description provided for @restore.
  ///
  /// In ar, this message translates to:
  /// **'استعادة'**
  String get restore;

  /// No description provided for @deletePermanently.
  ///
  /// In ar, this message translates to:
  /// **'حذف نهائي'**
  String get deletePermanently;

  /// No description provided for @habitNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم العادة'**
  String get habitNameLabel;

  /// No description provided for @daysEmptyMeansEveryDay.
  ///
  /// In ar, this message translates to:
  /// **'الأيام (فارغ = كل يوم)'**
  String get daysEmptyMeansEveryDay;

  /// No description provided for @everyDay.
  ///
  /// In ar, this message translates to:
  /// **'كل يوم'**
  String get everyDay;

  /// No description provided for @reminderTimeOptional.
  ///
  /// In ar, this message translates to:
  /// **'وقت التذكير (اختياري)'**
  String get reminderTimeOptional;

  /// No description provided for @archiveHabitTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف العادة؟'**
  String get archiveHabitTitle;

  /// No description provided for @archiveHabitConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد أرشفة \"{name}\"؟'**
  String archiveHabitConfirm(String name);

  /// No description provided for @archive.
  ///
  /// In ar, this message translates to:
  /// **'أرشفة'**
  String get archive;

  /// No description provided for @days7Suffix.
  ///
  /// In ar, this message translates to:
  /// **'7 أيام'**
  String get days7Suffix;

  /// No description provided for @weekday1Short.
  ///
  /// In ar, this message translates to:
  /// **'إث'**
  String get weekday1Short;

  /// No description provided for @weekday2Short.
  ///
  /// In ar, this message translates to:
  /// **'ثل'**
  String get weekday2Short;

  /// No description provided for @weekday3Short.
  ///
  /// In ar, this message translates to:
  /// **'أر'**
  String get weekday3Short;

  /// No description provided for @weekday4Short.
  ///
  /// In ar, this message translates to:
  /// **'خم'**
  String get weekday4Short;

  /// No description provided for @weekday5Short.
  ///
  /// In ar, this message translates to:
  /// **'جم'**
  String get weekday5Short;

  /// No description provided for @weekday6Short.
  ///
  /// In ar, this message translates to:
  /// **'سب'**
  String get weekday6Short;

  /// No description provided for @weekday7Short.
  ///
  /// In ar, this message translates to:
  /// **'أح'**
  String get weekday7Short;

  /// No description provided for @statsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإحصائيات'**
  String get statsTitle;

  /// No description provided for @statToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get statToday;

  /// No description provided for @statThisWeek.
  ///
  /// In ar, this message translates to:
  /// **'هذا الأسبوع'**
  String get statThisWeek;

  /// No description provided for @noPlanned.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد مخطط'**
  String get noPlanned;

  /// No description provided for @percentCompleted.
  ///
  /// In ar, this message translates to:
  /// **'{percent}% مكتمل'**
  String percentCompleted(int percent);

  /// No description provided for @last7Days.
  ///
  /// In ar, this message translates to:
  /// **'آخر 7 أيام'**
  String get last7Days;

  /// No description provided for @legendPlanned.
  ///
  /// In ar, this message translates to:
  /// **'مخطط'**
  String get legendPlanned;

  /// No description provided for @legendDone.
  ///
  /// In ar, this message translates to:
  /// **'منجز'**
  String get legendDone;

  /// No description provided for @chartTypeBar.
  ///
  /// In ar, this message translates to:
  /// **'أعمدة'**
  String get chartTypeBar;

  /// No description provided for @chartTypePie.
  ///
  /// In ar, this message translates to:
  /// **'دائري'**
  String get chartTypePie;

  /// No description provided for @chartTypeLine.
  ///
  /// In ar, this message translates to:
  /// **'زمني'**
  String get chartTypeLine;

  /// No description provided for @todayBreakdownLabel.
  ///
  /// In ar, this message translates to:
  /// **'توزيع اليوم'**
  String get todayBreakdownLabel;

  /// No description provided for @completionTrendLabel.
  ///
  /// In ar, this message translates to:
  /// **'اتجاه نسبة الإنجاز'**
  String get completionTrendLabel;

  /// No description provided for @remainingLabel.
  ///
  /// In ar, this message translates to:
  /// **'متبقي'**
  String get remainingLabel;

  /// No description provided for @itemDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف \"{title}\"'**
  String itemDeleted(String title);

  /// No description provided for @undo.
  ///
  /// In ar, this message translates to:
  /// **'تراجع'**
  String get undo;

  /// No description provided for @backupSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'النسخ الاحتياطي'**
  String get backupSectionTitle;

  /// No description provided for @backupButton.
  ///
  /// In ar, this message translates to:
  /// **'حفظ نسخة احتياطية'**
  String get backupButton;

  /// No description provided for @backupHint.
  ///
  /// In ar, this message translates to:
  /// **'يحفظ كل بياناتك في ملف تقدر ترفعه على درايف أو ترسله لنفسك'**
  String get backupHint;

  /// No description provided for @restoreButton.
  ///
  /// In ar, this message translates to:
  /// **'استعادة من نسخة احتياطية'**
  String get restoreButton;

  /// No description provided for @restoreHint.
  ///
  /// In ar, this message translates to:
  /// **'يستبدل كل البيانات الحالية ببيانات الملف'**
  String get restoreHint;

  /// No description provided for @backupDone.
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء النسخة الاحتياطية ({count} عنصر)'**
  String backupDone(int count);

  /// No description provided for @restoreDone.
  ///
  /// In ar, this message translates to:
  /// **'تمت الاستعادة ({count} عنصر)'**
  String restoreDone(int count);

  /// No description provided for @restoreCancelled.
  ///
  /// In ar, this message translates to:
  /// **'أُلغيت الاستعادة'**
  String get restoreCancelled;

  /// No description provided for @restoreConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'استبدال كل البيانات؟'**
  String get restoreConfirmTitle;

  /// No description provided for @restoreConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'سيتم حذف كل بياناتك الحالية واستبدالها بمحتوى الملف. لا يمكن التراجع.'**
  String get restoreConfirmBody;

  /// No description provided for @backupFailed.
  ///
  /// In ar, this message translates to:
  /// **'فشلت العملية: {error}'**
  String backupFailed(String error);

  /// No description provided for @statsReportTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقرير الإحصائيات'**
  String get statsReportTitle;

  /// No description provided for @statsReportButton.
  ///
  /// In ar, this message translates to:
  /// **'تقرير وطباعة الإحصائيات'**
  String get statsReportButton;

  /// No description provided for @periodLabel.
  ///
  /// In ar, this message translates to:
  /// **'الفترة'**
  String get periodLabel;

  /// No description provided for @periodWeek.
  ///
  /// In ar, this message translates to:
  /// **'أسبوع'**
  String get periodWeek;

  /// No description provided for @periodMonth.
  ///
  /// In ar, this message translates to:
  /// **'شهر'**
  String get periodMonth;

  /// No description provided for @periodCustom.
  ///
  /// In ar, this message translates to:
  /// **'مخصص'**
  String get periodCustom;

  /// No description provided for @printButton.
  ///
  /// In ar, this message translates to:
  /// **'طباعة'**
  String get printButton;

  /// No description provided for @shareButton.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة'**
  String get shareButton;

  /// No description provided for @myPlanButton.
  ///
  /// In ar, this message translates to:
  /// **'خطتي'**
  String get myPlanButton;

  /// No description provided for @planDraftsTitle.
  ///
  /// In ar, this message translates to:
  /// **'خطتي'**
  String get planDraftsTitle;

  /// No description provided for @noPlanDraftsYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد خطط بعد، أنشئ واحدة'**
  String get noPlanDraftsYet;

  /// No description provided for @newPlanDraftTitle.
  ///
  /// In ar, this message translates to:
  /// **'خطة جديدة'**
  String get newPlanDraftTitle;

  /// No description provided for @planNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم الخطة'**
  String get planNameLabel;

  /// No description provided for @planDaysLabel.
  ///
  /// In ar, this message translates to:
  /// **'المدة (أيام)'**
  String get planDaysLabel;

  /// No description provided for @planItemsLabel.
  ///
  /// In ar, this message translates to:
  /// **'بنود الخطة'**
  String get planItemsLabel;

  /// No description provided for @addPlanItemLabel.
  ///
  /// In ar, this message translates to:
  /// **'إضافة بند'**
  String get addPlanItemLabel;

  /// No description provided for @planItemTitleLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم البند'**
  String get planItemTitleLabel;

  /// No description provided for @planItemGoalLabel.
  ///
  /// In ar, this message translates to:
  /// **'الهدف (اختياري)'**
  String get planItemGoalLabel;

  /// No description provided for @resultUnset.
  ///
  /// In ar, this message translates to:
  /// **'لم يُقيّم'**
  String get resultUnset;

  /// No description provided for @resultAchieved.
  ///
  /// In ar, this message translates to:
  /// **'تحقق'**
  String get resultAchieved;

  /// No description provided for @resultNotAchieved.
  ///
  /// In ar, this message translates to:
  /// **'لم يتحقق'**
  String get resultNotAchieved;

  /// No description provided for @planCompletionLabel.
  ///
  /// In ar, this message translates to:
  /// **'نسبة تحقيق الخطة'**
  String get planCompletionLabel;

  /// No description provided for @deletePlanDraftTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف الخطة؟'**
  String get deletePlanDraftTitle;

  /// No description provided for @deletePlanDraftConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد حذف \"{name}\" نهائيًا؟'**
  String deletePlanDraftConfirm(String name);

  /// No description provided for @challengesTitle.
  ///
  /// In ar, this message translates to:
  /// **'التحديات'**
  String get challengesTitle;

  /// No description provided for @noChallengesYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تحديات بعد، ابدأ واحدًا'**
  String get noChallengesYet;

  /// No description provided for @newChallengeTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحدي جديد'**
  String get newChallengeTitle;

  /// No description provided for @challengeNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم التحدي'**
  String get challengeNameLabel;

  /// No description provided for @challengeDaysLabel.
  ///
  /// In ar, this message translates to:
  /// **'عدد الأيام'**
  String get challengeDaysLabel;

  /// No description provided for @challengeTasksLabel.
  ///
  /// In ar, this message translates to:
  /// **'المهام'**
  String get challengeTasksLabel;

  /// No description provided for @addTaskLabel.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مهمة'**
  String get addTaskLabel;

  /// No description provided for @taskNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم المهمة'**
  String get taskNameLabel;

  /// No description provided for @taskHasTimeLabel.
  ///
  /// In ar, this message translates to:
  /// **'لهذه المهمة وقت محدد'**
  String get taskHasTimeLabel;

  /// No description provided for @dayOfLabel.
  ///
  /// In ar, this message translates to:
  /// **'اليوم {current} من {total}'**
  String dayOfLabel(int current, int total);

  /// No description provided for @challengeCompleted.
  ///
  /// In ar, this message translates to:
  /// **'تم إنجاز التحدي! 🎉'**
  String get challengeCompleted;

  /// No description provided for @deleteChallengeTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف التحدي؟'**
  String get deleteChallengeTitle;

  /// No description provided for @deleteChallengeConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد حذف \"{name}\" نهائيًا؟'**
  String deleteChallengeConfirm(String name);

  /// No description provided for @navGym.
  ///
  /// In ar, this message translates to:
  /// **'النادي'**
  String get navGym;

  /// No description provided for @gymTitle.
  ///
  /// In ar, this message translates to:
  /// **'النادي'**
  String get gymTitle;

  /// No description provided for @noExercisesYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تمارين بعد، أضف واحدًا'**
  String get noExercisesYet;

  /// No description provided for @newExerciseTitle.
  ///
  /// In ar, this message translates to:
  /// **'تمرين جديد'**
  String get newExerciseTitle;

  /// No description provided for @editExerciseTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل اسم التمرين'**
  String get editExerciseTitle;

  /// No description provided for @exerciseNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم التمرين'**
  String get exerciseNameLabel;

  /// No description provided for @startSessionLabel.
  ///
  /// In ar, this message translates to:
  /// **'بدء جلسة جديدة'**
  String get startSessionLabel;

  /// No description provided for @setLabel.
  ///
  /// In ar, this message translates to:
  /// **'مجموعة'**
  String get setLabel;

  /// No description provided for @addSetLabel.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مجموعة'**
  String get addSetLabel;

  /// No description provided for @repsLabel.
  ///
  /// In ar, this message translates to:
  /// **'التكرارات'**
  String get repsLabel;

  /// No description provided for @weightLabel.
  ///
  /// In ar, this message translates to:
  /// **'الوزن (كجم)'**
  String get weightLabel;

  /// No description provided for @toFailureLabel.
  ///
  /// In ar, this message translates to:
  /// **'وصلت للفشل العضلي'**
  String get toFailureLabel;

  /// No description provided for @sessionSavedTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملخص الجلسة'**
  String get sessionSavedTitle;

  /// No description provided for @totalVolumeLabel.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الحجم'**
  String get totalVolumeLabel;

  /// No description provided for @bestSetLabel.
  ///
  /// In ar, this message translates to:
  /// **'أفضل مجموعة'**
  String get bestSetLabel;

  /// No description provided for @noSessionsYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد جلسات بعد لهذا التمرين'**
  String get noSessionsYet;

  /// No description provided for @deleteExerciseTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف التمرين؟'**
  String get deleteExerciseTitle;

  /// No description provided for @deleteExerciseConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد حذف \"{name}\" وكل سجلاته؟'**
  String deleteExerciseConfirm(String name);

  /// No description provided for @sessionsCountLabel.
  ///
  /// In ar, this message translates to:
  /// **'{count} جلسة'**
  String sessionsCountLabel(int count);

  /// No description provided for @weightValue.
  ///
  /// In ar, this message translates to:
  /// **'{value} كجم'**
  String weightValue(String value);

  /// No description provided for @planDraftSummary.
  ///
  /// In ar, this message translates to:
  /// **'{days} يوم • {items} بند'**
  String planDraftSummary(int days, int items);

  /// No description provided for @bestWeightLabel.
  ///
  /// In ar, this message translates to:
  /// **'أفضل وزن'**
  String get bestWeightLabel;

  /// No description provided for @vsLastSession.
  ///
  /// In ar, this message translates to:
  /// **'مقارنة بالجلسة السابقة'**
  String get vsLastSession;

  /// No description provided for @noComparison.
  ///
  /// In ar, this message translates to:
  /// **'أول جلسة لك — استمر!'**
  String get noComparison;

  /// No description provided for @saveSession.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الجلسة'**
  String get saveSession;

  /// No description provided for @exportTitle.
  ///
  /// In ar, this message translates to:
  /// **'تصدير سجل التمارين'**
  String get exportTitle;

  /// No description provided for @exportExerciseLabel.
  ///
  /// In ar, this message translates to:
  /// **'التمرين'**
  String get exportExerciseLabel;

  /// No description provided for @allExercises.
  ///
  /// In ar, this message translates to:
  /// **'كل التمارين'**
  String get allExercises;

  /// No description provided for @exportFromLabel.
  ///
  /// In ar, this message translates to:
  /// **'من تاريخ'**
  String get exportFromLabel;

  /// No description provided for @exportToLabel.
  ///
  /// In ar, this message translates to:
  /// **'إلى تاريخ'**
  String get exportToLabel;

  /// No description provided for @exportFormatLabel.
  ///
  /// In ar, this message translates to:
  /// **'الصيغة'**
  String get exportFormatLabel;

  /// No description provided for @formatMarkdown.
  ///
  /// In ar, this message translates to:
  /// **'Markdown‏ (.md)'**
  String get formatMarkdown;

  /// No description provided for @formatPdf.
  ///
  /// In ar, this message translates to:
  /// **'PDF'**
  String get formatPdf;

  /// No description provided for @exportButton.
  ///
  /// In ar, this message translates to:
  /// **'تصدير'**
  String get exportButton;

  /// No description provided for @exportNoData.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بيانات ضمن هذا النطاق'**
  String get exportNoData;

  /// No description provided for @pickDateRange.
  ///
  /// In ar, this message translates to:
  /// **'اختيار الفترة'**
  String get pickDateRange;

  /// No description provided for @exportPreviewTitle.
  ///
  /// In ar, this message translates to:
  /// **'معاينة المحتوى'**
  String get exportPreviewTitle;

  /// No description provided for @exportPreviewInfo.
  ///
  /// In ar, this message translates to:
  /// **'عدد التمارين المختارة: {count}'**
  String exportPreviewInfo(int count);

  /// No description provided for @continueLabel.
  ///
  /// In ar, this message translates to:
  /// **'متابعة ومشاركة'**
  String get continueLabel;

  /// No description provided for @settingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settingsTitle;

  /// No description provided for @profileSection.
  ///
  /// In ar, this message translates to:
  /// **'الحساب الشخصي'**
  String get profileSection;

  /// No description provided for @nameLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get nameLabel;

  /// No description provided for @namePlaceholder.
  ///
  /// In ar, this message translates to:
  /// **'أدخل اسمك'**
  String get namePlaceholder;

  /// No description provided for @languageSection.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get languageSection;

  /// No description provided for @languageArabic.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languageEnglish.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageGerman.
  ///
  /// In ar, this message translates to:
  /// **'Deutsch'**
  String get languageGerman;

  /// No description provided for @appearanceSection.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get appearanceSection;

  /// No description provided for @themeSystem.
  ///
  /// In ar, this message translates to:
  /// **'حسب النظام'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In ar, this message translates to:
  /// **'نهاري'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ar, this message translates to:
  /// **'داكن'**
  String get themeDark;

  /// No description provided for @colorThemeSection.
  ///
  /// In ar, this message translates to:
  /// **'لون التطبيق'**
  String get colorThemeSection;

  /// No description provided for @colorTeal.
  ///
  /// In ar, this message translates to:
  /// **'فيروزي'**
  String get colorTeal;

  /// No description provided for @colorIndigo.
  ///
  /// In ar, this message translates to:
  /// **'نيلي'**
  String get colorIndigo;

  /// No description provided for @colorPurple.
  ///
  /// In ar, this message translates to:
  /// **'بنفسجي'**
  String get colorPurple;

  /// No description provided for @colorOrange.
  ///
  /// In ar, this message translates to:
  /// **'برتقالي'**
  String get colorOrange;

  /// No description provided for @colorRose.
  ///
  /// In ar, this message translates to:
  /// **'وردي'**
  String get colorRose;

  /// No description provided for @colorGreen.
  ///
  /// In ar, this message translates to:
  /// **'أخضر'**
  String get colorGreen;

  /// No description provided for @notificationsSection.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get notificationsSection;

  /// No description provided for @notificationsEnabled.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل تذكيرات المهام والعادات'**
  String get notificationsEnabled;

  /// No description provided for @testNotificationButton.
  ///
  /// In ar, this message translates to:
  /// **'إرسال إشعار تجريبي الآن'**
  String get testNotificationButton;

  /// No description provided for @testNotificationTitle.
  ///
  /// In ar, this message translates to:
  /// **'إشعار تجريبي 🔔'**
  String get testNotificationTitle;

  /// No description provided for @testNotificationBody.
  ///
  /// In ar, this message translates to:
  /// **'لو وصلك هذا، الإشعارات تعمل بشكل صحيح'**
  String get testNotificationBody;

  /// No description provided for @notificationStatusLabel.
  ///
  /// In ar, this message translates to:
  /// **'حالة صلاحية الإشعارات'**
  String get notificationStatusLabel;

  /// No description provided for @notifStatusGranted.
  ///
  /// In ar, this message translates to:
  /// **'مفعّلة ✓'**
  String get notifStatusGranted;

  /// No description provided for @notifStatusDenied.
  ///
  /// In ar, this message translates to:
  /// **'مرفوضة ✗ — اضغط للسماح'**
  String get notifStatusDenied;

  /// No description provided for @notifStatusPermanentlyDenied.
  ///
  /// In ar, this message translates to:
  /// **'مرفوضة نهائيًا — افتح الإعدادات يدويًا'**
  String get notifStatusPermanentlyDenied;

  /// No description provided for @notifStatusUnknown.
  ///
  /// In ar, this message translates to:
  /// **'غير معروفة'**
  String get notifStatusUnknown;

  /// No description provided for @openNotificationSettings.
  ///
  /// In ar, this message translates to:
  /// **'فتح إعدادات إشعارات التطبيق'**
  String get openNotificationSettings;

  /// No description provided for @testNotificationSent.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال الإشعار — تحقق من شريط الإشعارات الآن'**
  String get testNotificationSent;

  /// No description provided for @testNotificationFailed.
  ///
  /// In ar, this message translates to:
  /// **'فشل الإرسال: {error}'**
  String testNotificationFailed(String error);

  /// No description provided for @batteryOptimizationLabel.
  ///
  /// In ar, this message translates to:
  /// **'استثناء التطبيق من توفير البطارية'**
  String get batteryOptimizationLabel;

  /// No description provided for @batteryOptimizationHint.
  ///
  /// In ar, this message translates to:
  /// **'مهم لضمان وصول التذكيرات المجدولة في وقتها'**
  String get batteryOptimizationHint;

  /// No description provided for @batteryOptimizationGranted.
  ///
  /// In ar, this message translates to:
  /// **'مستثنى ✓'**
  String get batteryOptimizationGranted;

  /// No description provided for @batteryOptimizationNotGranted.
  ///
  /// In ar, this message translates to:
  /// **'غير مستثنى — اضغط للسماح'**
  String get batteryOptimizationNotGranted;

  /// No description provided for @batteryOptimizationOemHint.
  ///
  /// In ar, this message translates to:
  /// **'لو هاتفك شاومي/سامسونج/هواوي وغيره: زد أيضًا من إعدادات الهاتف نفسه (بطارية ← تشغيل تلقائي/بدون قيود لهذا التطبيق)'**
  String get batteryOptimizationOemHint;

  /// No description provided for @pendingRemindersLabel.
  ///
  /// In ar, this message translates to:
  /// **'التذكيرات المجدولة حاليًا'**
  String get pendingRemindersLabel;

  /// No description provided for @pendingRemindersCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} تذكير مسجّل في النظام'**
  String pendingRemindersCount(int count);

  /// No description provided for @aboutSection.
  ///
  /// In ar, this message translates to:
  /// **'عن التطبيق'**
  String get aboutSection;

  /// No description provided for @appVersion.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار'**
  String get appVersion;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
