import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../providers/plan_draft_provider.dart';

class _ItemDraft {
  final titleController = TextEditingController();
  final goalController = TextEditingController();
}

class AddPlanDraftSheet extends StatefulWidget {
  const AddPlanDraftSheet({super.key});

  @override
  State<AddPlanDraftSheet> createState() => _AddPlanDraftSheetState();
}

class _AddPlanDraftSheetState extends State<AddPlanDraftSheet> {
  final _nameController = TextEditingController();
  final _daysController = TextEditingController(text: '30');
  final List<_ItemDraft> _items = [_ItemDraft()];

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
          Text(t.newPlanDraftTitle, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            decoration: InputDecoration(labelText: t.planNameLabel),
            autofocus: true,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _daysController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: t.planDaysLabel),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(t.planItemsLabel, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 8),
          ...List.generate(_items.length, (i) {
            final draft = _items[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        TextField(
                          controller: draft.titleController,
                          decoration: InputDecoration(labelText: t.planItemTitleLabel),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: draft.goalController,
                          decoration: InputDecoration(labelText: t.planItemGoalLabel),
                        ),
                      ],
                    ),
                  ),
                  if (_items.length > 1)
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() => _items.removeAt(i)),
                    ),
                ],
              ),
            );
          }),
          TextButton.icon(
            onPressed: () => setState(() => _items.add(_ItemDraft())),
            icon: const Icon(Icons.add),
            label: Text(t.addPlanItemLabel),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () async {
              final name = _nameController.text.trim();
              final days = int.tryParse(_daysController.text.trim()) ?? 0;
              final validItems = _items
                  .where((i) => i.titleController.text.trim().isNotEmpty)
                  .map((i) => (
                        title: i.titleController.text.trim(),
                        goal: i.goalController.text.trim().isEmpty
                            ? null
                            : i.goalController.text.trim(),
                      ))
                  .toList();
              if (name.isEmpty || days <= 0 || validItems.isEmpty) return;

              await context.read<PlanDraftProvider>().addDraft(
                    name: name,
                    days: days,
                    items: validItems,
                  );
              if (context.mounted) Navigator.pop(context);
            },
            child: Text(t.save),
          ),
        ],
      ),
    );
  }
}
