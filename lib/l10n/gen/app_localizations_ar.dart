// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'خططي';

  @override
  String get navSchedule => 'جدولي';

  @override
  String get navToday => 'اليوم';

  @override
  String get navCalendar => 'التقويم';

  @override
  String get navHabits => 'العادات';

  @override
  String get navChallenges => 'تحدي';

  @override
  String get navStats => 'إحصائيات';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get add => 'إضافة';

  @override
  String get edit => 'تعديل';

  @override
  String get optionalSuffix => '(اختياري)';

  @override
  String get todayButton => 'اليوم';

  @override
  String doneOfTotal(int done, int total) {
    return '$done من $total مكتمل';
  }

  @override
  String get nothingPlannedToday => 'لا يوجد شيء مخطط لهذا اليوم';

  @override
  String get planSectionLabel => 'الخطة';

  @override
  String get habitsSectionLabel => 'العادات';

  @override
  String get addItemTitle => 'إضافة عنصر جديد';

  @override
  String get titleFieldLabel => 'العنوان';

  @override
  String get notesFieldLabel => 'ملاحظات (اختياري)';

  @override
  String get startTimeLabel => 'وقت البداية';

  @override
  String get endTimeLabel => 'وقت النهاية';

  @override
  String get typeWork => 'دوام';

  @override
  String get typeAppointment => 'موعد';

  @override
  String get typeTask => 'مهمة';

  @override
  String get scheduleConfirmed => 'تم جدولة التذكير ✓';

  @override
  String get scheduleSkippedPastTime => 'لم تتم الجدولة: الوقت المحدد قد فات';

  @override
  String get scheduleSkippedDisabled => 'الإشعارات معطّلة من الإعدادات';

  @override
  String get scheduleError => 'تعذّرت جدولة التذكير';

  @override
  String get calendarTitle => 'التقويم';

  @override
  String get nothingThisDay => 'لا يوجد شيء في هذا اليوم';

  @override
  String get habitsTitle => 'العادات';

  @override
  String get noHabitsYet => 'لا توجد عادات بعد، أضف واحدة';

  @override
  String get newHabitTitle => 'عادة جديدة';

  @override
  String get editHabitTitle => 'تعديل العادة';

  @override
  String get notifyForThisHabit => 'تذكيرني بهذه العادة';

  @override
  String get archivedHabitsTitle => 'الأرشيف';

  @override
  String get noArchivedHabits => 'لا توجد عادات مؤرشفة';

  @override
  String get restore => 'استعادة';

  @override
  String get deletePermanently => 'حذف نهائي';

  @override
  String get habitNameLabel => 'اسم العادة';

  @override
  String get daysEmptyMeansEveryDay => 'الأيام (فارغ = كل يوم)';

  @override
  String get everyDay => 'كل يوم';

  @override
  String get reminderTimeOptional => 'وقت التذكير (اختياري)';

  @override
  String get archiveHabitTitle => 'حذف العادة؟';

  @override
  String archiveHabitConfirm(String name) {
    return 'هل تريد أرشفة \"$name\"؟';
  }

  @override
  String get archive => 'أرشفة';

  @override
  String get days7Suffix => '7 أيام';

  @override
  String get weekday1Short => 'إث';

  @override
  String get weekday2Short => 'ثل';

  @override
  String get weekday3Short => 'أر';

  @override
  String get weekday4Short => 'خم';

  @override
  String get weekday5Short => 'جم';

  @override
  String get weekday6Short => 'سب';

  @override
  String get weekday7Short => 'أح';

  @override
  String get statsTitle => 'الإحصائيات';

  @override
  String get statToday => 'اليوم';

  @override
  String get statThisWeek => 'هذا الأسبوع';

  @override
  String get noPlanned => 'لا يوجد مخطط';

  @override
  String percentCompleted(int percent) {
    return '$percent% مكتمل';
  }

  @override
  String get last7Days => 'آخر 7 أيام';

  @override
  String get legendPlanned => 'مخطط';

  @override
  String get legendDone => 'منجز';

  @override
  String get chartTypeBar => 'أعمدة';

  @override
  String get chartTypePie => 'دائري';

  @override
  String get chartTypeLine => 'زمني';

  @override
  String get todayBreakdownLabel => 'توزيع اليوم';

  @override
  String get completionTrendLabel => 'اتجاه نسبة الإنجاز';

  @override
  String get remainingLabel => 'متبقي';

  @override
  String itemDeleted(String title) {
    return 'تم حذف \"$title\"';
  }

  @override
  String get undo => 'تراجع';

  @override
  String get backupSectionTitle => 'النسخ الاحتياطي';

  @override
  String get backupButton => 'حفظ نسخة احتياطية';

  @override
  String get backupHint =>
      'يحفظ كل بياناتك في ملف تقدر ترفعه على درايف أو ترسله لنفسك';

  @override
  String get restoreButton => 'استعادة من نسخة احتياطية';

  @override
  String get restoreHint => 'يستبدل كل البيانات الحالية ببيانات الملف';

  @override
  String backupDone(int count) {
    return 'تم إنشاء النسخة الاحتياطية ($count عنصر)';
  }

  @override
  String restoreDone(int count) {
    return 'تمت الاستعادة ($count عنصر)';
  }

  @override
  String get restoreCancelled => 'أُلغيت الاستعادة';

  @override
  String get restoreConfirmTitle => 'استبدال كل البيانات؟';

  @override
  String get restoreConfirmBody =>
      'سيتم حذف كل بياناتك الحالية واستبدالها بمحتوى الملف. لا يمكن التراجع.';

  @override
  String backupFailed(String error) {
    return 'فشلت العملية: $error';
  }

  @override
  String get statsReportTitle => 'تقرير الإحصائيات';

  @override
  String get statsReportButton => 'تقرير وطباعة الإحصائيات';

  @override
  String get periodLabel => 'الفترة';

  @override
  String get periodWeek => 'أسبوع';

  @override
  String get periodMonth => 'شهر';

  @override
  String get periodCustom => 'مخصص';

  @override
  String get printButton => 'طباعة';

  @override
  String get shareButton => 'مشاركة';

  @override
  String get myPlanButton => 'خطتي';

  @override
  String get planDraftsTitle => 'خطتي';

  @override
  String get noPlanDraftsYet => 'لا توجد خطط بعد، أنشئ واحدة';

  @override
  String get newPlanDraftTitle => 'خطة جديدة';

  @override
  String get planNameLabel => 'اسم الخطة';

  @override
  String get planDaysLabel => 'المدة (أيام)';

  @override
  String get planItemsLabel => 'بنود الخطة';

  @override
  String get addPlanItemLabel => 'إضافة بند';

  @override
  String get planItemTitleLabel => 'اسم البند';

  @override
  String get planItemGoalLabel => 'الهدف (اختياري)';

  @override
  String get resultUnset => 'لم يُقيّم';

  @override
  String get resultAchieved => 'تحقق';

  @override
  String get resultNotAchieved => 'لم يتحقق';

  @override
  String get planCompletionLabel => 'نسبة تحقيق الخطة';

  @override
  String get deletePlanDraftTitle => 'حذف الخطة؟';

  @override
  String deletePlanDraftConfirm(String name) {
    return 'هل تريد حذف \"$name\" نهائيًا؟';
  }

  @override
  String get challengesTitle => 'التحديات';

  @override
  String get noChallengesYet => 'لا توجد تحديات بعد، ابدأ واحدًا';

  @override
  String get newChallengeTitle => 'تحدي جديد';

  @override
  String get challengeNameLabel => 'اسم التحدي';

  @override
  String get challengeDaysLabel => 'عدد الأيام';

  @override
  String get challengeTasksLabel => 'المهام';

  @override
  String get addTaskLabel => 'إضافة مهمة';

  @override
  String get taskNameLabel => 'اسم المهمة';

  @override
  String get taskHasTimeLabel => 'لهذه المهمة وقت محدد';

  @override
  String dayOfLabel(int current, int total) {
    return 'اليوم $current من $total';
  }

  @override
  String get challengeCompleted => 'تم إنجاز التحدي! 🎉';

  @override
  String get deleteChallengeTitle => 'حذف التحدي؟';

  @override
  String deleteChallengeConfirm(String name) {
    return 'هل تريد حذف \"$name\" نهائيًا؟';
  }

  @override
  String get navGym => 'النادي';

  @override
  String get gymTitle => 'النادي';

  @override
  String get noExercisesYet => 'لا توجد تمارين بعد، أضف واحدًا';

  @override
  String get newExerciseTitle => 'تمرين جديد';

  @override
  String get editExerciseTitle => 'تعديل اسم التمرين';

  @override
  String get exerciseNameLabel => 'اسم التمرين';

  @override
  String get startSessionLabel => 'بدء جلسة جديدة';

  @override
  String get setLabel => 'مجموعة';

  @override
  String get addSetLabel => 'إضافة مجموعة';

  @override
  String get repsLabel => 'التكرارات';

  @override
  String get weightLabel => 'الوزن (كجم)';

  @override
  String get toFailureLabel => 'وصلت للفشل العضلي';

  @override
  String get sessionSavedTitle => 'ملخص الجلسة';

  @override
  String get totalVolumeLabel => 'إجمالي الحجم';

  @override
  String get bestSetLabel => 'أفضل مجموعة';

  @override
  String get noSessionsYet => 'لا توجد جلسات بعد لهذا التمرين';

  @override
  String get deleteExerciseTitle => 'حذف التمرين؟';

  @override
  String deleteExerciseConfirm(String name) {
    return 'هل تريد حذف \"$name\" وكل سجلاته؟';
  }

  @override
  String sessionsCountLabel(int count) {
    return '$count جلسة';
  }

  @override
  String weightValue(String value) {
    return '$value كجم';
  }

  @override
  String planDraftSummary(int days, int items) {
    return '$days يوم • $items بند';
  }

  @override
  String get bestWeightLabel => 'أفضل وزن';

  @override
  String get vsLastSession => 'مقارنة بالجلسة السابقة';

  @override
  String get noComparison => 'أول جلسة لك — استمر!';

  @override
  String get saveSession => 'حفظ الجلسة';

  @override
  String get exportTitle => 'تصدير سجل التمارين';

  @override
  String get exportExerciseLabel => 'التمرين';

  @override
  String get allExercises => 'كل التمارين';

  @override
  String get exportFromLabel => 'من تاريخ';

  @override
  String get exportToLabel => 'إلى تاريخ';

  @override
  String get exportFormatLabel => 'الصيغة';

  @override
  String get formatMarkdown => 'Markdown‏ (.md)';

  @override
  String get formatPdf => 'PDF';

  @override
  String get exportButton => 'تصدير';

  @override
  String get exportNoData => 'لا توجد بيانات ضمن هذا النطاق';

  @override
  String get pickDateRange => 'اختيار الفترة';

  @override
  String get exportPreviewTitle => 'معاينة المحتوى';

  @override
  String exportPreviewInfo(int count) {
    return 'عدد التمارين المختارة: $count';
  }

  @override
  String get continueLabel => 'متابعة ومشاركة';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get profileSection => 'الحساب الشخصي';

  @override
  String get nameLabel => 'الاسم';

  @override
  String get namePlaceholder => 'أدخل اسمك';

  @override
  String get languageSection => 'اللغة';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get appearanceSection => 'المظهر';

  @override
  String get themeSystem => 'حسب النظام';

  @override
  String get themeLight => 'نهاري';

  @override
  String get themeDark => 'داكن';

  @override
  String get colorThemeSection => 'لون التطبيق';

  @override
  String get colorTeal => 'فيروزي';

  @override
  String get colorIndigo => 'نيلي';

  @override
  String get colorPurple => 'بنفسجي';

  @override
  String get colorOrange => 'برتقالي';

  @override
  String get colorRose => 'وردي';

  @override
  String get colorGreen => 'أخضر';

  @override
  String get notificationsSection => 'الإشعارات';

  @override
  String get notificationsEnabled => 'تفعيل تذكيرات المهام والعادات';

  @override
  String get testNotificationButton => 'إرسال إشعار تجريبي الآن';

  @override
  String get testNotificationTitle => 'إشعار تجريبي 🔔';

  @override
  String get testNotificationBody => 'لو وصلك هذا، الإشعارات تعمل بشكل صحيح';

  @override
  String get notificationStatusLabel => 'حالة صلاحية الإشعارات';

  @override
  String get notifStatusGranted => 'مفعّلة ✓';

  @override
  String get notifStatusDenied => 'مرفوضة ✗ — اضغط للسماح';

  @override
  String get notifStatusPermanentlyDenied =>
      'مرفوضة نهائيًا — افتح الإعدادات يدويًا';

  @override
  String get notifStatusUnknown => 'غير معروفة';

  @override
  String get openNotificationSettings => 'فتح إعدادات إشعارات التطبيق';

  @override
  String get testNotificationSent =>
      'تم إرسال الإشعار — تحقق من شريط الإشعارات الآن';

  @override
  String testNotificationFailed(String error) {
    return 'فشل الإرسال: $error';
  }

  @override
  String get batteryOptimizationLabel => 'استثناء التطبيق من توفير البطارية';

  @override
  String get batteryOptimizationHint =>
      'مهم لضمان وصول التذكيرات المجدولة في وقتها';

  @override
  String get batteryOptimizationGranted => 'مستثنى ✓';

  @override
  String get batteryOptimizationNotGranted => 'غير مستثنى — اضغط للسماح';

  @override
  String get batteryOptimizationOemHint =>
      'لو هاتفك شاومي/سامسونج/هواوي وغيره: زد أيضًا من إعدادات الهاتف نفسه (بطارية ← تشغيل تلقائي/بدون قيود لهذا التطبيق)';

  @override
  String get pendingRemindersLabel => 'التذكيرات المجدولة حاليًا';

  @override
  String pendingRemindersCount(int count) {
    return '$count تذكير مسجّل في النظام';
  }

  @override
  String get aboutSection => 'عن التطبيق';

  @override
  String get appVersion => 'الإصدار';
}
