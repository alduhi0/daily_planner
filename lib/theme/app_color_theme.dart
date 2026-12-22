import 'package:flutter/material.dart';

enum AppColorTheme { teal, indigo, purple, orange, rose, green }

extension AppColorThemeX on AppColorTheme {
  Color get seed {
    switch (this) {
      case AppColorTheme.teal:
        return Colors.teal;
      case AppColorTheme.indigo:
        return Colors.indigo;
      case AppColorTheme.purple:
        return Colors.deepPurple;
      case AppColorTheme.orange:
        return Colors.deepOrange;
      case AppColorTheme.rose:
        return Colors.pink;
      case AppColorTheme.green:
        return Colors.green;
    }
  }
}
