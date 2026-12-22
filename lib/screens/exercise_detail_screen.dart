import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../models/exercise.dart';
import '../providers/gym_provider.dart';
import '../widgets/log_session_sheet.dart';

class ExerciseDetailScreen extends StatelessWidget {
  final Exercise exercise;
  const ExerciseDetailScreen({super.key, required this.exercise});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final provider = context.watch<GymProvider>();
    final matches = provider.exercises.where((e) => e.id == exercise.id);
    final currentExercise = matches.isEmpty ? exercise : matches.first;
    final sessions = provider.sessionsFor(exercise.id);
    final bestEver = provider.bestWeightEver(exercise.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(currentExercise.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _showRenameDialog(context, t, currentExercise),
          ),
        ],
      ),
      body: Column(
        children: [
          if (bestEver != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(t.bestWeightLabel),
                      Text(t.weightValue(bestEver.toStringAsFixed(1)),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                ),
              ),
            ),
          Expanded(
            child: sessions.isEmpty
                ? Center(child: Text(t.noSessionsYet))
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: sessions.length,
                    itemBuilder: (context, index) {
                      final session = sessions[index];
                      final sets = provider.setsFor(session.id);
                      final volume = provider.sessionVolume(session.id);
                      final date = DateTime.parse(session.date);
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            builder: (_) => LogSessionSheet(
                              exerciseId: exercise.id,
                              editingSessionId: session.id,
                              initialSets: sets,
                            ),
                          ),
                          onLongPress: () => _confirmDeleteSession(context, t, session.id),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(DateFormat('d MMMM yyyy', locale).format(date),
                                        style: const TextStyle(fontWeight: FontWeight.bold)),
                                    Row(
                                      children: [
                                        Text(t.weightValue(volume.toStringAsFixed(1)),
                                            style: TextStyle(color: Colors.grey.shade600)),
                                        const SizedBox(width: 4),
                                        const Icon(Icons.edit_outlined, size: 15, color: Colors.grey),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: sets.map((s) {
                                    return Chip(
                                      label: Text(
                                          '${s.reps}×${s.weight.toStringAsFixed(1)}${s.toFailure ? ' 🔥' : ''}'),
                                      visualDensity: VisualDensity.compact,
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (_) => LogSessionSheet(exerciseId: exercise.id),
        ),
        icon: const Icon(Icons.add),
        label: Text(t.startSessionLabel),
      ),
    );
  }

  void _confirmDeleteSession(BuildContext context, AppLocalizations t, String sessionId) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(t.delete),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t.cancel),
          ),
          TextButton(
            onPressed: () {
              context.read<GymProvider>().deleteSession(sessionId);
              Navigator.pop(context);
            },
            child: Text(t.delete),
          ),
        ],
      ),
    );
  }

  void _showRenameDialog(BuildContext context, AppLocalizations t, Exercise current) {
    final controller = TextEditingController(text: current.name);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(t.editExerciseTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(labelText: t.exerciseNameLabel),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t.cancel),
          ),
          TextButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isEmpty) return;
              context.read<GymProvider>().renameExercise(current.id, name);
              Navigator.pop(context);
            },
            child: Text(t.save),
          ),
        ],
      ),
    );
  }
}
