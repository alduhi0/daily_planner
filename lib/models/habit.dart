class Habit {
  final String id;
  final String name;
  final String notes;
  /// Weekdays this habit applies to, 1 = Monday .. 7 = Sunday. Empty = every day.
  final List<int> weekdays;
  final String? reminderTime; // HH:mm
  final bool notificationsEnabled;
  final bool archived;
  final String createdAt;

  Habit({
    required this.id,
    required this.name,
    this.notes = '',
    this.weekdays = const [],
    this.reminderTime,
    this.notificationsEnabled = true,
    this.archived = false,
    required this.createdAt,
  });

  Habit copyWith({
    String? name,
    String? notes,
    List<int>? weekdays,
    String? reminderTime,
    bool clearReminderTime = false,
    bool? notificationsEnabled,
    bool? archived,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      notes: notes ?? this.notes,
      weekdays: weekdays ?? this.weekdays,
      reminderTime:
          clearReminderTime ? null : (reminderTime ?? this.reminderTime),
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      archived: archived ?? this.archived,
      createdAt: createdAt,
    );
  }

  bool appliesOn(DateTime date) {
    if (weekdays.isEmpty) return true;
    return weekdays.contains(date.weekday);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'notes': notes,
      'weekdays': weekdays.join(','),
      'reminderTime': reminderTime,
      'notificationsEnabled': notificationsEnabled ? 1 : 0,
      'archived': archived ? 1 : 0,
      'createdAt': createdAt,
    };
  }

  factory Habit.fromMap(Map<String, dynamic> map) {
    final weekdaysStr = map['weekdays'] as String? ?? '';
    return Habit(
      id: map['id'] as String,
      name: map['name'] as String,
      notes: map['notes'] as String? ?? '',
      weekdays: weekdaysStr.isEmpty
          ? []
          : weekdaysStr.split(',').map((e) => int.parse(e)).toList(),
      reminderTime: map['reminderTime'] as String?,
      notificationsEnabled: (map['notificationsEnabled'] as int? ?? 1) == 1,
      archived: (map['archived'] as int) == 1,
      createdAt: map['createdAt'] as String,
    );
  }
}
