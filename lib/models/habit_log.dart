class HabitLog {
  final String id;
  final String habitId;
  final String date; // yyyy-MM-dd
  final bool done;

  HabitLog({
    required this.id,
    required this.habitId,
    required this.date,
    required this.done,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'habitId': habitId,
      'date': date,
      'done': done ? 1 : 0,
    };
  }

  factory HabitLog.fromMap(Map<String, dynamic> map) {
    return HabitLog(
      id: map['id'] as String,
      habitId: map['habitId'] as String,
      date: map['date'] as String,
      done: (map['done'] as int) == 1,
    );
  }
}
