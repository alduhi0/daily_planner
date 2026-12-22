import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../models/exercise.dart';
import '../providers/gym_provider.dart';
import '../widgets/export_sessions_sheet.dart';
import 'exercise_detail_screen.dart';

class GymScreen extends StatelessWidget {
  const GymScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final provider = context.watch<GymProvider>();
    final exercises = provider.exercises;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.gymTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.ios_share),
            tooltip: t.exportTitle,
            onPressed: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (_) => const ExportSessionsSheet(),
            ),
          ),
        ],
      ),
      body: exercises.isEmpty
          ? Center(child: Text(t.noExercisesYet))
          : ListView.builder(
              padding: const EdgeInsets.only(top: 8, bottom: 80),
              itemCount: exercises.length,
              itemBuilder: (context, index) {
                final exercise = exercises[index];
                final sessions = provider.sessionsFor(exercise.id);
                final best = provider.bestWeightEver(exercise.id);
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.deepOrange.withValues(alpha: 0.15),
                      child: const Icon(Icons.fitness_center, color: Colors.deepOrange),
                    ),
                    title: Text(exercise.name),
                    subtitle: Text(
                      best == null
                          ? t.sessionsCountLabel(sessions.length)
                          : '${t.sessionsCountLabel(sessions.length)} • ${t.bestWeightLabel}: ${t.weightValue(best.toStringAsFixed(1))}',
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ExerciseDetailScreen(exercise: exercise),
                      ),
                    ),
                    onLongPress: () => _confirmDelete(context, t, exercise),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddExerciseDialog(context, t),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddExerciseDialog(BuildContext context, AppLocalizations t) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(t.newExerciseTitle),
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
              context.read<GymProvider>().addExercise(name);
              Navigator.pop(context);
            },
            child: Text(t.save),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, AppLocalizations t, Exercise e) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(t.deleteExerciseTitle),
        content: Text(t.deleteExerciseConfirm(e.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t.cancel),
          ),
          TextButton(
            onPressed: () {
              context.read<GymProvider>().deleteExercise(e.id);
              Navigator.pop(context);
            },
            child: Text(t.delete),
          ),
        ],
      ),
    );
  }
}
