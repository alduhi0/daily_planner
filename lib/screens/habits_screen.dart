import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../providers/habit_provider.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/weekday_labels.dart';
import 'archived_habits_screen.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final weekdays = weekdayShortLabels(t);
    final habitProvider = context.watch<HabitProvider>();
    final habits = habitProvider.habits;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.habitsTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.archive_outlined),
            tooltip: t.archivedHabitsTitle,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ArchivedHabitsScreen()),
            ),
          ),
        ],
      ),
      body: habits.isEmpty
          ? Center(child: Text(t.noHabitsYet))
          : ListView.builder(
              padding: const EdgeInsets.only(top: 8, bottom: 80),
              itemCount: habits.length,
              itemBuilder: (context, index) {
                final habit = habits[index];
                final rate = habitProvider.completionRate(habit.id);
                final streak = habitProvider.currentStreak(habit.id);
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: ListTile(
                    onTap: () => showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => AddHabitSheet(existing: habit),
                    ),
                    leading: CircleAvatar(
                      backgroundColor: Colors.purple.withValues(alpha: 0.15),
                      child: Icon(
                        habit.notificationsEnabled
                            ? Icons.repeat
                            : Icons.notifications_off_outlined,
                        color: Colors.purple,
                      ),
                    ),
                    title: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(child: Text(habit.name, overflow: TextOverflow.ellipsis)),
                        if (streak > 0) ...[
                          const SizedBox(width: 6),
                          const Text('🔥', style: TextStyle(fontSize: 12)),
                          Text('$streak',
                              style: const TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ],
                    ),
                    subtitle: Text(
                      habit.weekdays.isEmpty
                          ? t.everyDay
                          : habit.weekdays.map((d) => weekdays[d]).join(t.localeName == 'ar' ? '، ' : ', '),
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('${(rate * 100).round()}%',
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text(t.days7Suffix, style: const TextStyle(fontSize: 10)),
                      ],
                    ),
                    onLongPress: () => showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: Text(t.archiveHabitTitle),
                        content: Text(t.archiveHabitConfirm(habit.name)),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(t.cancel),
                          ),
                          TextButton(
                            onPressed: () {
                              context.read<HabitProvider>().archiveHabit(habit.id);
                              Navigator.pop(context);
                            },
                            child: Text(t.archive),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (_) => const AddHabitSheet(),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
