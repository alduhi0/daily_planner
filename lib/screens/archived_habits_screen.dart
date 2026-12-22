import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../providers/habit_provider.dart';

class ArchivedHabitsScreen extends StatelessWidget {
  const ArchivedHabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final provider = context.watch<HabitProvider>();
    final archived = provider.archivedHabits;

    return Scaffold(
      appBar: AppBar(title: Text(t.archivedHabitsTitle)),
      body: archived.isEmpty
          ? Center(child: Text(t.noArchivedHabits))
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: archived.length,
              itemBuilder: (context, index) {
                final habit = archived[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: ListTile(
                    leading: const Icon(Icons.archive_outlined),
                    title: Text(habit.name),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.restore),
                          tooltip: t.restore,
                          onPressed: () =>
                              context.read<HabitProvider>().unarchiveHabit(habit.id),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          tooltip: t.deletePermanently,
                          onPressed: () => showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: Text(t.deletePermanently),
                              content: Text(habit.name),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text(t.cancel),
                                ),
                                TextButton(
                                  onPressed: () {
                                    context
                                        .read<HabitProvider>()
                                        .deleteHabitPermanently(habit.id);
                                    Navigator.pop(context);
                                  },
                                  child: Text(t.delete),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
