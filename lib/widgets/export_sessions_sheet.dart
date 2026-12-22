import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../models/exercise.dart';
import '../providers/gym_provider.dart';
import '../services/export_service.dart';

enum _ExportFormat { markdown, pdf }

class ExportSessionsSheet extends StatefulWidget {
  const ExportSessionsSheet({super.key});

  @override
  State<ExportSessionsSheet> createState() => _ExportSessionsSheetState();
}

DateTimeRange _normalizedRange(DateTimeRange r) {
  return r.start.isAfter(r.end) ? DateTimeRange(start: r.end, end: r.start) : r;
}

class _ExportSessionsSheetState extends State<ExportSessionsSheet> {
  final Set<String> _selectedExerciseIds = {}; // empty = all
  // Defaults to just today; the user widens the range when they want history.
  DateTimeRange _range = _normalizedRange(DateTimeRange(
    start: DateTime.now(),
    end: DateTime.now(),
  ));
  _ExportFormat _format = _ExportFormat.markdown;
  bool _exporting = false;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final gymProvider = context.watch<GymProvider>();
    final exercises = gymProvider.exercises;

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
          Text(t.exportTitle, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Text(t.exportExerciseLabel),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              FilterChip(
                label: Text(t.allExercises),
                selected: _selectedExerciseIds.isEmpty,
                onSelected: (_) => setState(() => _selectedExerciseIds.clear()),
              ),
              ...exercises.map((Exercise e) {
                final selected = _selectedExerciseIds.contains(e.id);
                return FilterChip(
                  label: Text(e.name),
                  selected: selected,
                  onSelected: (v) => setState(() {
                    if (v) {
                      _selectedExerciseIds.add(e.id);
                    } else {
                      _selectedExerciseIds.remove(e.id);
                    }
                  }),
                );
              }),
            ],
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              final picked = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime.now().add(const Duration(days: 1)),
                initialDateRange: _range,
              );
              if (picked != null) {
                setState(() => _range = _normalizedRange(picked));
              }
            },
            icon: const Icon(Icons.date_range),
            label: Text(
                '${DateFormat('yyyy-MM-dd', locale).format(_range.start)} → ${DateFormat('yyyy-MM-dd', locale).format(_range.end)}'),
          ),
          const SizedBox(height: 12),
          Text(t.exportFormatLabel),
          const SizedBox(height: 6),
          SegmentedButton<_ExportFormat>(
            segments: [
              ButtonSegment(value: _ExportFormat.markdown, label: Text(t.formatMarkdown)),
              ButtonSegment(value: _ExportFormat.pdf, label: Text(t.formatPdf)),
            ],
            selected: {_format},
            onSelectionChanged: (s) => setState(() => _format = s.first),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _exporting
                ? null
                : () async {
                    final selected = _selectedExerciseIds.isEmpty
                        ? exercises
                        : exercises.where((e) => _selectedExerciseIds.contains(e.id)).toList();
                    final md = ExportService.buildMarkdown(
                      provider: gymProvider,
                      exercises: selected,
                      start: _range.start,
                      end: _range.end,
                    );
                    // Raw counts computed independently of the markdown string,
                    // so we can tell a data problem apart from a formatting one.
                    var totalSessions = 0;
                    var totalSets = 0;
                    for (final ex in selected) {
                      final exSessions = gymProvider.sessionsFor(ex.id);
                      totalSessions += exSessions.length;
                      for (final s in exSessions) {
                        totalSets += gymProvider.setsFor(s.id).length;
                      }
                    }
                    if (!context.mounted) return;
                    final confirmed = await _showPreview(
                        context, t, selected.length, totalSessions, totalSets, md);
                    if (confirmed != true || !context.mounted) return;

                    setState(() => _exporting = true);
                    final filenameBase =
                        'workout_${DateFormat('yyyyMMdd').format(_range.start)}_${DateFormat('yyyyMMdd').format(_range.end)}';
                    try {
                      if (_format == _ExportFormat.markdown) {
                        await ExportService.shareMarkdown(md, filenameBase);
                      } else {
                        await ExportService.sharePdf(
                          provider: gymProvider,
                          exercises: selected,
                          start: _range.start,
                          end: _range.end,
                          filenameBase: filenameBase,
                        );
                      }
                      if (context.mounted) Navigator.pop(context);
                    } finally {
                      if (mounted) setState(() => _exporting = false);
                    }
                  },
            icon: _exporting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.ios_share),
            label: Text(t.exportButton),
          ),
        ],
      ),
    );
  }

  Future<bool?> _showPreview(BuildContext context, AppLocalizations t, int exerciseCount,
      int totalSessions, int totalSets, String markdown) {
    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(t.exportPreviewTitle),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.exportPreviewInfo(exerciseCount)),
              Text('Sessions (all-time, any date): $totalSessions'),
              Text('Sets (all-time, any date): $totalSets'),
              const SizedBox(height: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 300),
                child: SingleChildScrollView(
                  child: SelectableText(
                    markdown.trim().isEmpty ? '(—)' : markdown,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.continueLabel),
          ),
        ],
      ),
    );
  }
}
