import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../models/workout_set.dart';
import '../providers/gym_provider.dart';

class _SetDraft {
  final repsController = TextEditingController();
  final weightController = TextEditingController();
  bool toFailure = false;

  _SetDraft();

  _SetDraft.fromSet(WorkoutSet set)
      : toFailure = set.toFailure {
    repsController.text = set.reps.toString();
    weightController.text = set.weight.toString();
  }
}

class LogSessionSheet extends StatefulWidget {
  final String exerciseId;
  /// When editing an existing session, pass its id and current sets.
  final String? editingSessionId;
  final List<WorkoutSet>? initialSets;

  const LogSessionSheet({
    super.key,
    required this.exerciseId,
    this.editingSessionId,
    this.initialSets,
  });

  bool get isEditing => editingSessionId != null;

  @override
  State<LogSessionSheet> createState() => _LogSessionSheetState();
}

class _LogSessionSheetState extends State<LogSessionSheet> {
  late final List<_SetDraft> _sets = widget.initialSets != null && widget.initialSets!.isNotEmpty
      ? widget.initialSets!.map((s) => _SetDraft.fromSet(s)).toList()
      : [_SetDraft()];

  @override
  void dispose() {
    for (final s in _sets) {
      s.repsController.dispose();
      s.weightController.dispose();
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
          Text(widget.isEditing ? t.edit : t.startSessionLabel,
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          ...List.generate(_sets.length, (i) {
                final draft = _sets[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Text('${t.setLabel} ${i + 1}',
                                  style: const TextStyle(fontWeight: FontWeight.bold)),
                              const Spacer(),
                              if (_sets.length > 1)
                                IconButton(
                                  icon: const Icon(Icons.close, size: 18),
                                  onPressed: () => setState(() => _sets.removeAt(i)),
                                ),
                            ],
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: draft.repsController,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(labelText: t.repsLabel),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: draft.weightController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(decimal: true),
                                  decoration: InputDecoration(labelText: t.weightLabel),
                                ),
                              ),
                            ],
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            title: Text(t.toFailureLabel, style: const TextStyle(fontSize: 13)),
                            value: draft.toFailure,
                            onChanged: (v) => setState(() => draft.toFailure = v),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
          TextButton.icon(
            onPressed: () => setState(() => _sets.add(_SetDraft())),
            icon: const Icon(Icons.add),
            label: Text(t.addSetLabel),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () async {
              final validSets = _sets
                  .where((s) =>
                      s.repsController.text.trim().isNotEmpty &&
                      s.weightController.text.trim().isNotEmpty)
                  .map((s) => (
                        reps: int.tryParse(s.repsController.text.trim()) ?? 0,
                        weight: double.tryParse(s.weightController.text.trim()) ?? 0,
                        toFailure: s.toFailure,
                      ))
                  .where((s) => s.reps > 0)
                  .toList();
              if (validSets.isEmpty) return;

              final provider = context.read<GymProvider>();

              if (widget.isEditing) {
                await provider.updateSessionSets(widget.editingSessionId!, validSets);
                if (context.mounted) Navigator.pop(context);
                return;
              }

              final previous = provider.lastSessionBefore(widget.exerciseId);
              final session = await provider.addSession(
                exerciseId: widget.exerciseId,
                date: DateTime.now(),
                sets: validSets,
              );
              if (!context.mounted) return;
              Navigator.pop(context);
              _showSummary(context, t, provider, session.id, previous?.id);
            },
            child: Text(widget.isEditing ? t.save : t.saveSession),
          ),
        ],
      ),
    );
  }

  void _showSummary(BuildContext context, AppLocalizations t, GymProvider provider,
      String sessionId, String? previousSessionId) {
    final volume = provider.sessionVolume(sessionId);
    final best = provider.sessionBestWeight(sessionId) ?? 0;
    String comparisonText = t.noComparison;
    if (previousSessionId != null) {
      final prevVolume = provider.sessionVolume(previousSessionId);
      final diff = volume - prevVolume;
      final sign = diff >= 0 ? '+' : '';
      comparisonText = t.weightValue('$sign${diff.toStringAsFixed(1)}');
    }
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(t.sessionSavedTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${t.totalVolumeLabel}: ${t.weightValue(volume.toStringAsFixed(1))}'),
            const SizedBox(height: 6),
            Text('${t.bestSetLabel}: ${t.weightValue(best.toStringAsFixed(1))}'),
            const SizedBox(height: 6),
            Text('${t.vsLastSession}: $comparisonText'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t.save),
          ),
        ],
      ),
    );
  }
}
