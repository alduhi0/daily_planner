import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../models/challenge.dart';
import '../providers/challenge_provider.dart';
import '../widgets/add_challenge_sheet.dart';
import 'challenge_detail_screen.dart';

class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final provider = context.watch<ChallengeProvider>();
    final challenges = provider.challenges;

    return Scaffold(
      appBar: AppBar(title: Text(t.challengesTitle)),
      body: challenges.isEmpty
          ? Center(child: Text(t.noChallengesYet))
          : ListView.builder(
              padding: const EdgeInsets.only(top: 8, bottom: 80),
              itemCount: challenges.length,
              itemBuilder: (context, index) {
                final c = challenges[index];
                final daysProgress = provider.daysProgress(c);
                final todayProgress = provider.todayProgress(c);
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChallengeDetailScreen(challenge: c),
                      ),
                    ),
                    onLongPress: () => _confirmDelete(context, t, c),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.emoji_events_outlined,
                                  color: Colors.deepPurple),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(c.name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold, fontSize: 15)),
                              ),
                              Text(
                                t.dayOfLabel(
                                    c.currentDayNumber.clamp(0, c.totalDays),
                                    c.totalDays),
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: daysProgress.clamp(0, 1),
                              minHeight: 6,
                              color: Colors.deepPurple,
                              backgroundColor: Colors.deepPurple.withValues(alpha: 0.12),
                            ),
                          ),
                          if (!c.isFinished) ...[
                            const SizedBox(height: 8),
                            Text(
                              t.percentCompleted((todayProgress * 100).round()),
                              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                            ),
                          ] else
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(t.challengeCompleted,
                                  style: const TextStyle(
                                      fontSize: 12, fontWeight: FontWeight.bold)),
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
          builder: (_) => const AddChallengeSheet(),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _confirmDelete(BuildContext context, AppLocalizations t, Challenge c) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(t.deleteChallengeTitle),
        content: Text(t.deleteChallengeConfirm(c.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t.cancel),
          ),
          TextButton(
            onPressed: () {
              context.read<ChallengeProvider>().deleteChallenge(c.id);
              Navigator.pop(context);
            },
            child: Text(t.delete),
          ),
        ],
      ),
    );
  }
}
