import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:daily_planner/l10n/gen/app_localizations_ar.dart';
import 'package:daily_planner/main.dart';

void main() {
  testWidgets('App launches and shows bottom navigation', (WidgetTester tester) async {
    await tester.pumpWidget(const DailyPlannerApp());
    await tester.pumpAndSettle();

    // Arabic is the default locale.
    final t = AppLocalizationsAr();
    final navBar = find.byType(NavigationBar);
    for (final label in [
      t.navSchedule,
      t.navHabits,
      t.navChallenges,
      t.navGym,
      t.navStats,
    ]) {
      expect(find.descendant(of: navBar, matching: find.text(label)),
          findsOneWidget);
    }
  });
}
