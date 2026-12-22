import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../db/database_helper.dart';
import '../models/plan_draft.dart';

class PlanDraftProvider extends ChangeNotifier {
  final _uuid = const Uuid();
  List<PlanDraft> _drafts = [];
  List<PlanDraftItem> _items = [];

  List<PlanDraft> get drafts =>
      [..._drafts]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  List<PlanDraftItem> itemsFor(String draftId) =>
      _items.where((i) => i.draftId == draftId).toList();

  double completionRate(String draftId) {
    final items = itemsFor(draftId);
    if (items.isEmpty) return 0;
    final achieved = items.where((i) => i.result == PlanItemResult.achieved).length;
    return achieved / items.length;
  }

  Future<void> load() async {
    final db = await DatabaseHelper.instance.database;
    final draftRows = await db.query('plan_drafts');
    final itemRows = await db.query('plan_draft_items');
    _drafts = draftRows.map((r) => PlanDraft.fromMap(r)).toList();
    _items = itemRows.map((r) => PlanDraftItem.fromMap(r)).toList();
    notifyListeners();
  }

  Future<void> addDraft({
    required String name,
    required int days,
    required List<({String title, String? goal})> items,
  }) async {
    final draft = PlanDraft(
      id: _uuid.v4(),
      name: name,
      days: days,
      createdAt: DateTime.now().toIso8601String(),
    );
    final db = await DatabaseHelper.instance.database;
    await db.insert('plan_drafts', draft.toMap());
    _drafts.add(draft);

    for (final item in items) {
      final draftItem = PlanDraftItem(
        id: _uuid.v4(),
        draftId: draft.id,
        title: item.title,
        goal: item.goal,
      );
      await db.insert('plan_draft_items', draftItem.toMap());
      _items.add(draftItem);
    }
    notifyListeners();
  }

  Future<void> addItem(String draftId, {required String title, String? goal}) async {
    final item = PlanDraftItem(
      id: _uuid.v4(),
      draftId: draftId,
      title: title,
      goal: goal,
    );
    final db = await DatabaseHelper.instance.database;
    await db.insert('plan_draft_items', item.toMap());
    _items.add(item);
    notifyListeners();
  }

  Future<void> updateItem(String itemId, {required String title, String? goal}) async {
    final index = _items.indexWhere((i) => i.id == itemId);
    if (index == -1) return;
    final updated = _items[index].copyWith(
      title: title,
      goal: goal,
      clearGoal: goal == null,
    );
    final db = await DatabaseHelper.instance.database;
    await db.update('plan_draft_items', updated.toMap(),
        where: 'id = ?', whereArgs: [itemId]);
    _items[index] = updated;
    notifyListeners();
  }

  Future<void> deleteItem(String itemId) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('plan_draft_items', where: 'id = ?', whereArgs: [itemId]);
    _items.removeWhere((i) => i.id == itemId);
    notifyListeners();
  }

  Future<void> setItemResult(String itemId, PlanItemResult result) async {
    final index = _items.indexWhere((i) => i.id == itemId);
    if (index == -1) return;
    final updated = _items[index].copyWith(result: result);
    final db = await DatabaseHelper.instance.database;
    await db.update('plan_draft_items', updated.toMap(),
        where: 'id = ?', whereArgs: [itemId]);
    _items[index] = updated;
    notifyListeners();
  }

  Future<void> deleteDraft(String id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('plan_draft_items', where: 'draftId = ?', whereArgs: [id]);
    await db.delete('plan_drafts', where: 'id = ?', whereArgs: [id]);
    _items.removeWhere((i) => i.draftId == id);
    _drafts.removeWhere((d) => d.id == id);
    notifyListeners();
  }
}
