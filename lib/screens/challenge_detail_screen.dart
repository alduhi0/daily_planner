import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../models/challenge.dart';
import '../providers/challenge_provider.dart';
import '../widgets/add_challenge_sheet.dart';

class ChallengeDetailScreen extends StatefulWidget {
  final Challenge challenge;
  const ChallengeDetailScreen({super.key, required this.challenge});

  @override
  State<ChallengeDetailScreen> createState() => _ChallengeDetailScreenState();
}

class _ChallengeDetailScreenState extends State<ChallengeDetailScreen> {
  late DateTime _viewedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _viewedDate = widget.challenge.includesDate(now) ? now : widget.challenge.start;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final provider = context.watch<ChallengeProvider>();
    // Re-read from the provider so edits made here show up immediately.
    final matches = provider.challenges.where((c) => c.id == widget.challenge.id);
    final challenge = matches.isEmpty ? widget.challenge : matches.first;
    final tasks = provider.tasksFor(challenge.id);
    final dayIndex = challenge.dayIndexFor(_viewedDate);
    final dayNumber = dayIndex + 1;
    final locale = Localizations.localeOf(context).languageCode;

    final canGoPrev = dayIndex > 0;
    final canGoNext = dayIndex < challenge.totalDays - 1;

    return Scaffold(
      appBar: AppBar(
        title: Text(challenge.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (_) => AddChallengeSheet(
                existing: challenge,
                existingTasks: tasks,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: canGoPrev
                      ? () => setState(() =>
                          _viewedDate = _viewedDate.subtract(const Duration(days: 1)))
                      : null,
                ),
                Column(
                  children: [
                    Text(
                      (locale == 'ar'
                              ? DateFormat('EEEE، d MMMM', locale)
                              : DateFormat.MMMMEEEEd(locale))
                          .format(_viewedDate),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      t.dayOfLabel(dayNumber, challenge.totalDays),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: canGoNext
                      ? () => setState(
                          () => _viewedDate = _viewedDate.add(const Duration(days: 1)))
                      : null,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: challenge.totalDays == 0
                    ? 0
                    : dayNumber / challenge.totalDays,
                minHeight: 6,
                color: Colors.deepPurple,
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(top: 12, bottom: 24),
              children: tasks.map((task) {
                final done = provider.isTaskDone(task.id, _viewedDate);
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.deepPurple.withValues(alpha: 0.15),
                      child: Icon(
                        task.hasTime ? Icons.schedule : Icons.flag_outlined,
                        color: Colors.deepPurple,
                      ),
                    ),
                    title: Text(
                      task.title,
                      style: TextStyle(
                        decoration: done ? TextDecoration.lineThrough : null,
                        color: done ? Colors.grey : null,
                      ),
                    ),
                    subtitle: task.hasTime && task.time != null
                        ? Text(task.time!)
                        : null,
                    trailing: Checkbox(
                      value: done,
                      onChanged: (_) =>
                          provider.toggleTaskDone(task.id, _viewedDate),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
