enum PlanItemType { work, appointment, task }

class PlanItem {
  final String id;
  final String title;
  final String notes;
  final PlanItemType type;
  final String date; // yyyy-MM-dd
  final String? startTime; // HH:mm
  final String? endTime; // HH:mm
  final bool isDone;
  final String createdAt;

  PlanItem({
    required this.id,
    required this.title,
    this.notes = '',
    required this.type,
    required this.date,
    this.startTime,
    this.endTime,
    this.isDone = false,
    required this.createdAt,
  });

  PlanItem copyWith({
    String? title,
    String? notes,
    PlanItemType? type,
    String? date,
    String? startTime,
    bool clearStartTime = false,
    String? endTime,
    bool clearEndTime = false,
    bool? isDone,
  }) {
    return PlanItem(
      id: id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      type: type ?? this.type,
      date: date ?? this.date,
      startTime: clearStartTime ? null : (startTime ?? this.startTime),
      endTime: clearEndTime ? null : (endTime ?? this.endTime),
      isDone: isDone ?? this.isDone,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'notes': notes,
      'type': type.name,
      'date': date,
      'startTime': startTime,
      'endTime': endTime,
      'isDone': isDone ? 1 : 0,
      'createdAt': createdAt,
    };
  }

  factory PlanItem.fromMap(Map<String, dynamic> map) {
    return PlanItem(
      id: map['id'] as String,
      title: map['title'] as String,
      notes: map['notes'] as String? ?? '',
      type: PlanItemType.values.firstWhere((e) => e.name == map['type']),
      date: map['date'] as String,
      startTime: map['startTime'] as String?,
      endTime: map['endTime'] as String?,
      isDone: (map['isDone'] as int) == 1,
      createdAt: map['createdAt'] as String,
    );
  }
}
