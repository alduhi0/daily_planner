import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../db/database_helper.dart';
import '../models/plan_item.dart';
import '../services/notification_service.dart';

class PlanProvider extends ChangeNotifier {
  final _uuid = const Uuid();
  List<PlanItem> _items = [];

  List<PlanItem> get items => _items;

  List<PlanItem> forDate(DateTime date) {
    final key = _dateKey(date);
    final list = _items.where((i) => i.date == key).toList();
    list.sort((a, b) {
      final at = a.startTime ?? '99:99';
      final bt = b.startTime ?? '99:99';
      return at.compareTo(bt);
    });
    return list;
  }

  List<PlanItem> forMonth(DateTime month) {
    final prefix =
        '${month.year.toString().padLeft(4, '0')}-${month.month.toString().padLeft(2, '0')}';
    return _items.where((i) => i.date.startsWith(prefix)).toList();
  }

  static String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Future<void> load() async {
    final db = await DatabaseHelper.instance.database;
    final rows = await db.query('plan_items');
    _items = rows.map((r) => PlanItem.fromMap(r)).toList();
    notifyListeners();
  }

  Future<ScheduleResult> addItem({
    required String title,
    String notes = '',
    required PlanItemType type,
    required DateTime date,
    String? startTime,
    String? endTime,
  }) async {
    final item = PlanItem(
      id: _uuid.v4(),
      title: title,
      notes: notes,
      type: type,
      date: _dateKey(date),
      startTime: startTime,
      endTime: endTime,
      createdAt: DateTime.now().toIso8601String(),
    );
    final db = await DatabaseHelper.instance.database;
    await db.insert('plan_items', item.toMap());
    _items.add(item);
    notifyListeners();
    return NotificationService.instance.scheduleForPlanItem(item);
  }

  Future<ScheduleResult> updateItem(
    String id, {
    required String title,
    String notes = '',
    required PlanItemType type,
    required DateTime date,
    String? startTime,
    String? endTime,
  }) async {
    final index = _items.indexWhere((i) => i.id == id);
    if (index == -1) return ScheduleResult.error;
    final updated = _items[index].copyWith(
      title: title,
      notes: notes,
      type: type,
      date: _dateKey(date),
      startTime: startTime,
      clearStartTime: startTime == null,
      endTime: endTime,
      clearEndTime: endTime == null,
    );
    final db = await DatabaseHelper.instance.database;
    await db.update('plan_items', updated.toMap(), where: 'id = ?', whereArgs: [id]);
    _items[index] = updated;
    notifyListeners();
    return NotificationService.instance.scheduleForPlanItem(updated);
  }

  Future<void> toggleDone(String id) async {
    final index = _items.indexWhere((i) => i.id == id);
    if (index == -1) return;
    final updated = _items[index].copyWith(isDone: !_items[index].isDone);
    final db = await DatabaseHelper.instance.database;
    await db.update('plan_items', updated.toMap(),
        where: 'id = ?', whereArgs: [id]);
    _items[index] = updated;
    notifyListeners();

    if (updated.isDone) {
      NotificationService.instance.cancelForPlanItem(id);
      _notifyNextUp(updated.date);
    } else {
      NotificationService.instance.scheduleForPlanItem(updated);
    }
  }

  void _notifyNextUp(String dateKey) {
    final today = _dateKey(DateTime.now());
    if (dateKey != today) return;
    final upcoming = _items.where((i) => i.date == dateKey && !i.isDone).toList()
      ..sort((a, b) => (a.startTime ?? '99:99').compareTo(b.startTime ?? '99:99'));
    if (upcoming.isEmpty) return;
    final next = upcoming.first;
    NotificationService.instance.showNextUpNudge(
      title: 'أحسنت! 👏 المهمة التالية',
      body: next.startTime != null ? '${next.title} — ${next.startTime}' : next.title,
    );
  }

  Future<void> deleteItem(String id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('plan_items', where: 'id = ?', whereArgs: [id]);
    _items.removeWhere((i) => i.id == id);
    notifyListeners();
    NotificationService.instance.cancelForPlanItem(id);
  }

  /// Puts a deleted item back exactly as it was, for undo.
  Future<void> restoreItem(PlanItem item) async {
    final db = await DatabaseHelper.instance.database;
    await db.insert('plan_items', item.toMap());
    if (!_items.any((i) => i.id == item.id)) _items.add(item);
    notifyListeners();
    NotificationService.instance.scheduleForPlanItem(item);
  }
}
