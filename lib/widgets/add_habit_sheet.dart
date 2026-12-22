import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../models/habit.dart';
import '../providers/habit_provider.dart';
import '../services/notification_service.dart';
import 'weekday_labels.dart';

class AddHabitSheet extends StatefulWidget {
  final Habit? existing;
  const AddHabitSheet({super.key, this.existing});

  @override
  State<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<AddHabitSheet> {
  late final _nameController =
      TextEditingController(text: widget.existing?.name ?? '');
  late final Set<int> _selectedDays = {...?widget.existing?.weekdays};
  TimeOfDay? _reminderTime;
  late bool _notificationsEnabled = widget.existing?.notificationsEnabled ?? true;

  @override
  void initState() {
    super.initState();
    final t = widget.existing?.reminderTime;
    if (t != null) {
      final parts = t.split(':').map(int.parse).toList();
      _reminderTime = TimeOfDay(hour: parts[0], minute: parts[1]);
    }
  }

  bool get _isEditing => widget.existing != null;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final weekdays = weekdayShortLabels(t);
    return Padding(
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
          Text(_isEditing ? t.editHabitTitle : t.newHabitTitle,
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            decoration: InputDecoration(labelText: t.habitNameLabel),
            autofocus: true,
          ),
          const SizedBox(height: 12),
          Text(t.daysEmptyMeansEveryDay),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: weekdays.entries.map((e) {
              final selected = _selectedDays.contains(e.key);
              return FilterChip(
                label: Text(e.value),
                selected: selected,
                onSelected: (v) => setState(() {
                  if (v) {
                    _selectedDays.add(e.key);
                  } else {
                    _selectedDays.remove(e.key);
                  }
                }),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: _reminderTime ?? TimeOfDay.now(),
              );
              if (picked != null) setState(() => _reminderTime = picked);
            },
            child: Text(_reminderTime == null
                ? t.reminderTimeOptional
                : _reminderTime!.format(context)),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.notifyForThisHabit),
            value: _notificationsEnabled,
            onChanged: (v) => setState(() => _notificationsEnabled = v),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () async {
              final name = _nameController.text.trim();
              if (name.isEmpty) return;
              final reminderTime = _reminderTime == null
                  ? null
                  : '${_reminderTime!.hour.toString().padLeft(2, '0')}:${_reminderTime!.minute.toString().padLeft(2, '0')}';
              final provider = context.read<HabitProvider>();
              final ScheduleResult result;
              if (_isEditing) {
                result = await provider.updateHabit(
                  widget.existing!.id,
                  name: name,
                  weekdays: _selectedDays.toList(),
                  reminderTime: reminderTime,
                  notificationsEnabled: _notificationsEnabled,
                );
              } else {
                result = await provider.addHabit(
                  name: name,
                  weekdays: _selectedDays.toList(),
                  reminderTime: reminderTime,
                  notificationsEnabled: _notificationsEnabled,
                );
              }
              if (!context.mounted) return;
              final message = switch (result) {
                ScheduleResult.scheduled => t.scheduleConfirmed,
                ScheduleResult.pastTime => t.scheduleSkippedPastTime,
                ScheduleResult.disabled => t.scheduleSkippedDisabled,
                ScheduleResult.error => t.scheduleError,
                ScheduleResult.noTime => null,
                ScheduleResult.unsupported => null,
              };
              final rootMessenger = ScaffoldMessenger.maybeOf(context);
              Navigator.pop(context);
              if (message != null) {
                rootMessenger?.showSnackBar(SnackBar(content: Text(message)));
              }
            },
            child: Text(t.save),
          ),
        ],
      ),
    );
  }
}
