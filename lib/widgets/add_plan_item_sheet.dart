import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../models/plan_item.dart';
import '../providers/plan_provider.dart';
import '../services/notification_service.dart';
import 'plan_item_tile.dart';

class AddPlanItemSheet extends StatefulWidget {
  final DateTime date;
  final PlanItem? existing;
  const AddPlanItemSheet({super.key, required this.date, this.existing});

  bool get isEditing => existing != null;

  @override
  State<AddPlanItemSheet> createState() => _AddPlanItemSheetState();
}

class _AddPlanItemSheetState extends State<AddPlanItemSheet> {
  late final _titleController = TextEditingController(text: widget.existing?.title ?? '');
  late final _notesController = TextEditingController(text: widget.existing?.notes ?? '');
  late PlanItemType _type = widget.existing?.type ?? PlanItemType.task;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;

  @override
  void initState() {
    super.initState();
    _startTime = _parseTime(widget.existing?.startTime);
    _endTime = _parseTime(widget.existing?.endTime);
  }

  TimeOfDay? _parseTime(String? value) {
    if (value == null) return null;
    final parts = value.split(':').map(int.parse).toList();
    return TimeOfDay(hour: parts[0], minute: parts[1]);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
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
          Row(
            children: [
              Expanded(
                child: Text(widget.isEditing ? t.edit : t.addItemTitle,
                    style: Theme.of(context).textTheme.titleLarge),
              ),
              if (widget.isEditing)
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () {
                    context.read<PlanProvider>().deleteItem(widget.existing!.id);
                    Navigator.pop(context);
                  },
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _titleController,
            decoration: InputDecoration(labelText: t.titleFieldLabel),
            autofocus: true,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notesController,
            decoration: InputDecoration(labelText: t.notesFieldLabel),
          ),
          const SizedBox(height: 12),
          SegmentedButton<PlanItemType>(
            segments: PlanItemType.values
                .map((type) =>
                    ButtonSegment(value: type, label: Text(typeLabel(t, type))))
                .toList(),
            selected: {_type},
            onSelectionChanged: (s) => setState(() => _type = s.first),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: _startTime ?? TimeOfDay.now(),
                    );
                    if (picked != null) setState(() => _startTime = picked);
                  },
                  child: Text(_startTime == null
                      ? t.startTimeLabel
                      : _startTime!.format(context)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: _endTime ?? TimeOfDay.now(),
                    );
                    if (picked != null) setState(() => _endTime = picked);
                  },
                  child: Text(_endTime == null
                      ? t.endTimeLabel
                      : _endTime!.format(context)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () async {
              if (_titleController.text.trim().isEmpty) return;
              final startTime = _startTime == null
                  ? null
                  : '${_startTime!.hour.toString().padLeft(2, '0')}:${_startTime!.minute.toString().padLeft(2, '0')}';
              final endTime = _endTime == null
                  ? null
                  : '${_endTime!.hour.toString().padLeft(2, '0')}:${_endTime!.minute.toString().padLeft(2, '0')}';
              final provider = context.read<PlanProvider>();
              final ScheduleResult result;
              if (widget.isEditing) {
                result = await provider.updateItem(
                  widget.existing!.id,
                  title: _titleController.text.trim(),
                  notes: _notesController.text.trim(),
                  type: _type,
                  date: widget.date,
                  startTime: startTime,
                  endTime: endTime,
                );
              } else {
                result = await provider.addItem(
                  title: _titleController.text.trim(),
                  notes: _notesController.text.trim(),
                  type: _type,
                  date: widget.date,
                  startTime: startTime,
                  endTime: endTime,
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
