import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'db/database_factory.dart';
import 'db/database_helper.dart';
import 'l10n/gen/app_localizations.dart';
import 'providers/challenge_provider.dart';
import 'providers/gym_provider.dart';
import 'providers/habit_provider.dart';
import 'providers/plan_draft_provider.dart';
import 'providers/plan_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/root_screen.dart';
import 'services/notification_service.dart';
import 'theme/app_color_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  configureDatabaseFactory();
  runApp(const DailyPlannerApp());
}

class DailyPlannerApp extends StatefulWidget {
  const DailyPlannerApp({super.key});

  @override
  State<DailyPlannerApp> createState() => _DailyPlannerAppState();
}

class _DailyPlannerAppState extends State<DailyPlannerApp> {
  final planProvider = PlanProvider();
  final habitProvider = HabitProvider();
  final challengeProvider = ChallengeProvider();
  final gymProvider = GymProvider();
  final planDraftProvider = PlanDraftProvider();
  final settingsProvider = SettingsProvider();

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await settingsProvider.load();
    DatabaseHelper.instance.demoLanguageCode =
        settingsProvider.locale.languageCode;
    NotificationService.instance.enabled = settingsProvider.notificationsEnabled;
    await NotificationService.instance.init();
    await NotificationService.instance.requestPermission();
    await NotificationService.instance
        .scheduleDailyReminders(settingsProvider.locale.languageCode);
    await planProvider.load();
    await habitProvider.load();
    await challengeProvider.load();
    await gymProvider.load();
    await planDraftProvider.load();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: planProvider),
        ChangeNotifierProvider.value(value: habitProvider),
        ChangeNotifierProvider.value(value: challengeProvider),
        ChangeNotifierProvider.value(value: gymProvider),
        ChangeNotifierProvider.value(value: planDraftProvider),
        ChangeNotifierProvider.value(value: settingsProvider),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          NotificationService.instance.enabled = settings.notificationsEnabled;
          return MaterialApp(
            onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
            debugShowCheckedModeBanner: false,
            locale: settings.locale,
            supportedLocales: supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            themeMode: settings.themeMode,
            theme: ThemeData(
              colorSchemeSeed: settings.colorTheme.seed,
              brightness: Brightness.light,
              useMaterial3: true,
            ),
            darkTheme: ThemeData(
              colorSchemeSeed: settings.colorTheme.seed,
              brightness: Brightness.dark,
              useMaterial3: true,
            ),
            builder: kIsWeb ? _phoneWidth : null,
            home: const RootScreen(),
          );
        },
      ),
    );
  }
}

/// The layouts are designed for phones, so on wide browser windows keep the app
/// in a centered column instead of stretching it.
Widget _phoneWidth(BuildContext context, Widget? child) {
  const maxWidth = 520.0;
  final media = MediaQuery.of(context);
  if (child == null || media.size.width <= maxWidth) {
    return child ?? const SizedBox.shrink();
  }
  return ColoredBox(
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
    child: Center(
      child: SizedBox(
        width: maxWidth,
        child: MediaQuery(
          data: media.copyWith(size: Size(maxWidth, media.size.height)),
          child: ClipRect(child: child),
        ),
      ),
    ),
  );
}
