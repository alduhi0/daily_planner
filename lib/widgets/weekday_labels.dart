import '../l10n/gen/app_localizations.dart';

/// Weekday short labels indexed by DateTime.weekday (1=Monday..7=Sunday).
Map<int, String> weekdayShortLabels(AppLocalizations t) => {
      1: t.weekday1Short,
      2: t.weekday2Short,
      3: t.weekday3Short,
      4: t.weekday4Short,
      5: t.weekday5Short,
      6: t.weekday6Short,
      7: t.weekday7Short,
    };
