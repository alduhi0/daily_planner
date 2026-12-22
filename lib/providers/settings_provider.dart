import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_color_theme.dart';

const _kThemeModeKey = 'settings.themeMode';
const _kColorThemeKey = 'settings.colorTheme';
const _kLocaleKey = 'settings.locale';
const _kUserNameKey = 'settings.userName';
const _kNotificationsEnabledKey = 'settings.notificationsEnabled';

const supportedLocales = [Locale('ar'), Locale('en'), Locale('de')];

class SettingsProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  AppColorTheme _colorTheme = AppColorTheme.teal;
  Locale _locale = const Locale('ar');
  String _userName = '';
  bool _notificationsEnabled = true;

  ThemeMode get themeMode => _themeMode;
  AppColorTheme get colorTheme => _colorTheme;
  Locale get locale => _locale;
  String get userName => _userName;
  bool get notificationsEnabled => _notificationsEnabled;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final themeStr = prefs.getString(_kThemeModeKey);
    _themeMode = ThemeMode.values.firstWhere(
      (m) => m.name == themeStr,
      orElse: () => ThemeMode.system,
    );
    final colorStr = prefs.getString(_kColorThemeKey);
    _colorTheme = AppColorTheme.values.firstWhere(
      (c) => c.name == colorStr,
      orElse: () => AppColorTheme.teal,
    );
    final localeCode = prefs.getString(_kLocaleKey);
    if (localeCode != null) {
      _locale = supportedLocales.firstWhere(
        (l) => l.languageCode == localeCode,
        orElse: () => const Locale('ar'),
      );
    } else if (kIsWeb) {
      // Demo visitors get their browser's language, or English.
      final browser = PlatformDispatcher.instance.locale.languageCode;
      _locale = supportedLocales.firstWhere(
        (l) => l.languageCode == browser,
        orElse: () => const Locale('en'),
      );
    }
    _userName = prefs.getString(_kUserNameKey) ?? '';
    _notificationsEnabled = prefs.getBool(_kNotificationsEnabledKey) ?? true;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kThemeModeKey, mode.name);
  }

  Future<void> setColorTheme(AppColorTheme theme) async {
    _colorTheme = theme;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kColorThemeKey, theme.name);
  }

  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLocaleKey, locale.languageCode);
  }

  Future<void> setUserName(String name) async {
    _userName = name;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUserNameKey, name);
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    _notificationsEnabled = enabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kNotificationsEnabledKey, enabled);
  }
}
