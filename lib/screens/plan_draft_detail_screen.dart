import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../models/plan_draft.dart';
import '../providers/plan_draft_provider.dart';

String _resultLabel(AppLocalizations t, PlanItemResult r) {
  switch (r) {
    case PlanItemResult.unset:
      return t.resultUnset;
    case PlanItemResult.achieved:
      return t.resultAchieved;
    case PlanItemResult.notAchieved:
      return t.resultNotAchieved;
  }
}

Color _resultColor(PlanItemResult r) {
  switch (r) {
    case PlanItemResult.unset:
      return Colors.grey;
    case PlanItemResult.achieved:
      return Colors.green;
    case PlanItemResult.notAchieved:
      return Colors.red;
  }
}

class PlanDraftDetailScreen extends StatelessWidget {
  final PlanDraft draft;
  const PlanDraftDetailScreen({super.key, required this.draft});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final provider = context.watch<PlanDraftProvider>();
    final items = provider.itemsFor(draft.id);
    final rate = provider.completionRate(draft.id);

    return Scaffold(
      appBar: AppBar(title: Text(draft.name)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(t.planCompletionLabel),
                Text('${(rate * 100).round()}%',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: rate, minHeight: 6, color: Colors.indigo),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 8, bottom: 80),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.title,
                                      style: const TextStyle(fontWeight: FontWeight.bold)),
                                  if (item.goal != null && item.goal!.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: Text(item.goal!,
                                          style: TextStyle(
                                              fontSize: 12, color: Colors.grey.shade600)),
                                    ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, size: 20),
                              onPressed: () => _showItemDialog(context, t, draft.id, item: item),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
                              onPressed: () => context
                                  .read<PlanDraftProvider>()
                                  .deleteItem(item.id),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        SegmentedButton<PlanItemResult>(
                          segments: PlanItemResult.values
                              .map((r) => ButtonSegment(
                                    value: r,
                                    label: Text(_resultLabel(t, r), style: const TextStyle(fontSize: 11)),
                                  ))
                              .toList(),
                          selected: {item.result},
                          style: ButtonStyle(
                            foregroundColor: WidgetStateProperty.resolveWith((states) {
                              if (states.contains(WidgetState.selected)) return Colors.white;
                              return null;
                            }),
                            backgroundColor: WidgetStateProperty.resolveWith((states) {
                              if (states.contains(WidgetState.selected)) {
                                return _resultColor(item.result);
                              }
                              return null;
                            }),
                          ),
                          onSelectionChanged: (s) => context
                              .read<PlanDraftProvider>()
                              .setItemResult(item.id, s.first),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showItemDialog(context, t, draft.id),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showItemDialog(BuildContext context, AppLocalizations t, String draftId,
      {PlanDraftItem? item}) {
    final titleController = TextEditingController(text: item?.title ?? '');
    final goalController = TextEditingController(text: item?.goal ?? '');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(item == null ? t.addPlanItemLabel : t.edit),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              autofocus: true,
              decoration: InputDecoration(labelText: t.planItemTitleLabel),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: goalController,
              decoration: InputDecoration(labelText: t.planItemGoalLabel),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t.cancel),
          ),
          TextButton(
            onPressed: () {
              final title = titleController.text.trim();
              if (title.isEmpty) return;
              final goal = goalController.text.trim().isEmpty
                  ? null
                  : goalController.text.trim();
              final provider = context.read<PlanDraftProvider>();
              if (item == null) {
                provider.addItem(draftId, title: title, goal: goal);
              } else {
                provider.updateItem(item.id, title: title, goal: goal);
              }
              Navigator.pop(context);
            },
            child: Text(t.save),
          ),
        ],
      ),
    );
  }
}
