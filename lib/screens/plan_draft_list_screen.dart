import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../models/plan_draft.dart';
import '../providers/plan_draft_provider.dart';
import '../widgets/add_plan_draft_sheet.dart';
import 'plan_draft_detail_screen.dart';

class PlanDraftListScreen extends StatelessWidget {
  const PlanDraftListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final provider = context.watch<PlanDraftProvider>();
    final drafts = provider.drafts;

    return Scaffold(
      appBar: AppBar(title: Text(t.planDraftsTitle)),
      body: drafts.isEmpty
          ? Center(child: Text(t.noPlanDraftsYet))
          : ListView.builder(
              padding: const EdgeInsets.only(top: 8, bottom: 80),
              itemCount: drafts.length,
              itemBuilder: (context, index) {
                final draft = drafts[index];
                final rate = provider.completionRate(draft.id);
                final itemsCount = provider.itemsFor(draft.id).length;
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.transparent,
                      child: Icon(Icons.assignment_outlined, color: Colors.indigo),
                    ),
                    title: Text(draft.name),
                    subtitle: Text(t.planDraftSummary(draft.days, itemsCount)),
                    trailing: Text('${(rate * 100).round()}%',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PlanDraftDetailScreen(draft: draft),
                      ),
                    ),
                    onLongPress: () => _confirmDelete(context, t, draft),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (_) => const AddPlanDraftSheet(),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _confirmDelete(BuildContext context, AppLocalizations t, PlanDraft draft) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(t.deletePlanDraftTitle),
        content: Text(t.deletePlanDraftConfirm(draft.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t.cancel),
          ),
          TextButton(
            onPressed: () {
              context.read<PlanDraftProvider>().deleteDraft(draft.id);
              Navigator.pop(context);
            },
            child: Text(t.delete),
          ),
        ],
      ),
    );
  }
}
