import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../models/challenge.dart';
import '../providers/challenge_provider.dart';

class _TaskDraft {
  /// Null for a task being added; set for one loaded from an existing
  /// challenge, so its completion history survives the edit.
  final String? id;
  final controller = TextEditingController();
  bool hasTime;
  TimeOfDay? time;

  _TaskDraft() : id = null, hasTime = false;

  _TaskDraft.fromTask(ChallengeTask task)
      : id = task.id,
        hasTime = task.hasTime {
    controller.text = task.title;
    if (task.time != null) {
      final parts = task.time!.split(':').map(int.parse).toList();
      time = TimeOfDay(hour: parts[0], minute: parts[1]);
    }
  }
}

class AddChallengeSheet extends StatefulWidget {
  final Challenge? existing;
  final List<ChallengeTask> existingTasks;

  const AddChallengeSheet({
    super.key,
    this.existing,
    this.existingTasks = const [],
  });

  bool get isEditing => existing != null;

  @override
  State<AddChallengeSheet> createState() => _AddChallengeSheetState();
}

class _AddChallengeSheetState extends State<AddChallengeSheet> {
  late final _nameController =
      TextEditingController(text: widget.existing?.name ?? '');
  late final _daysController = TextEditingController(
      text: '${widget.existing?.totalDays ?? 7}');
  late final List<_TaskDraft> _tasks = widget.existingTasks.isEmpty
      ? [_TaskDraft()]
      : widget.existingTasks.map((t) => _TaskDraft.fromTask(t)).toList();

  @override
  void dispose() {
    _nameController.dispose();
    _daysController.dispose();
    for (final t in _tasks) {
      t.controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.isEditing ? t.edit : t.newChallengeTitle,
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            decoration: InputDecoration(labelText: t.challengeNameLabel),
            autofocus: true,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _daysController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: t.challengeDaysLabel),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(t.challengeTasksLabel,
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 8),
          ...List.generate(_tasks.length, (i) {
            final draft = _tasks[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: draft.controller,
                          decoration: InputDecoration(labelText: t.taskNameLabel),
                        ),
                      ),
                      if (_tasks.length > 1)
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(() => _tasks.removeAt(i)),
                        ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(t.taskHasTimeLabel,
                              style: const TextStyle(fontSize: 13)),
                          value: draft.hasTime,
                          onChanged: (v) => setState(() => draft.hasTime = v),
                        ),
                      ),
                      if (draft.hasTime)
                        OutlinedButton(
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: draft.time ?? TimeOfDay.now(),
                            );
                            if (picked != null) setState(() => draft.time = picked);
                          },
                          child: Text(draft.time == null
                              ? '--:--'
                              : draft.time!.format(context)),
                        ),
                    ],
                  ),
                ],
              ),
            );
          }),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => setState(() => _tasks.add(_TaskDraft())),
              icon: const Icon(Icons.add),
              label: Text(t.addTaskLabel),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () async {
              final name = _nameController.text.trim();
              final days = int.tryParse(_daysController.text.trim()) ?? 0;
              final drafts =
                  _tasks.where((d) => d.controller.text.trim().isNotEmpty);
              String? timeOf(_TaskDraft d) => d.hasTime && d.time != null
                  ? '${d.time!.hour.toString().padLeft(2, '0')}:${d.time!.minute.toString().padLeft(2, '0')}'
                  : null;
              if (name.isEmpty || days <= 0 || drafts.isEmpty) return;

              final provider = context.read<ChallengeProvider>();
              if (widget.isEditing) {
                await provider.updateChallenge(
                  widget.existing!.id,
                  name: name,
                  totalDays: days,
                  tasks: drafts
                      .map((d) => (
                            id: d.id,
                            title: d.controller.text.trim(),
                            hasTime: d.hasTime,
                            time: timeOf(d),
                          ))
                      .toList(),
                );
              } else {
                await provider.addChallenge(
                  name: name,
                  totalDays: days,
                  startDate: DateTime.now(),
                  tasks: drafts
                      .map((d) => (
                            title: d.controller.text.trim(),
                            hasTime: d.hasTime,
                            time: timeOf(d),
                          ))
                      .toList(),
                );
              }
              if (context.mounted) Navigator.pop(context);
            },
            child: Text(t.save),
          ),
        ],
      ),
    );
  }
}
