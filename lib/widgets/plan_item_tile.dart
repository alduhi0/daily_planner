import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../models/plan_item.dart';
import '../providers/plan_provider.dart';
import 'add_plan_item_sheet.dart';

Color colorForType(PlanItemType type) {
  switch (type) {
    case PlanItemType.work:
      return Colors.indigo;
    case PlanItemType.appointment:
      return Colors.orange;
    case PlanItemType.task:
      return Colors.teal;
  }
}

IconData iconForType(PlanItemType type) {
  switch (type) {
    case PlanItemType.work:
      return Icons.work_outline;
    case PlanItemType.appointment:
      return Icons.event_outlined;
    case PlanItemType.task:
      return Icons.check_circle_outline;
  }
}

String typeLabel(AppLocalizations t, PlanItemType type) {
  switch (type) {
    case PlanItemType.work:
      return t.typeWork;
    case PlanItemType.appointment:
      return t.typeAppointment;
    case PlanItemType.task:
      return t.typeTask;
  }
}

class PlanItemTile extends StatelessWidget {
  final PlanItem item;
  const PlanItemTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final color = colorForType(item.type);
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) {
        final provider = context.read<PlanProvider>();
        final messenger = ScaffoldMessenger.of(context);
        final deleted = item;
        provider.deleteItem(deleted.id);
        messenger.clearSnackBars();
        messenger.showSnackBar(
          SnackBar(
            content: Text(t.itemDeleted(deleted.title)),
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: t.undo,
              onPressed: () => provider.restoreItem(deleted),
            ),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: ListTile(
          onTap: () => showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (_) => AddPlanItemSheet(date: DateTime.parse(item.date), existing: item),
          ),
          leading: CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.15),
            child: Icon(iconForType(item.type), color: color),
          ),
          title: Text(
            item.title,
            style: TextStyle(
              decoration: item.isDone ? TextDecoration.lineThrough : null,
              color: item.isDone ? Colors.grey : null,
            ),
          ),
          subtitle: Text(
            [
              typeLabel(t, item.type),
              if (item.startTime != null)
                item.endTime != null
                    ? '${item.startTime} - ${item.endTime}'
                    : item.startTime!,
              if (item.notes.isNotEmpty) item.notes,
            ].join(' • '),
          ),
          trailing: Checkbox(
            value: item.isDone,
            onChanged: (_) => context.read<PlanProvider>().toggleDone(item.id),
          ),
        ),
      ),
    );
  }
}
