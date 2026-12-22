class WorkoutSession {
  final String id;
  final String exerciseId;
  final String date; // yyyy-MM-dd
  final String createdAt;

  WorkoutSession({
    required this.id,
    required this.exerciseId,
    required this.date,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'exerciseId': exerciseId,
      'date': date,
      'createdAt': createdAt,
    };
  }

  factory WorkoutSession.fromMap(Map<String, dynamic> map) {
    return WorkoutSession(
      id: map['id'] as String,
      exerciseId: map['exerciseId'] as String,
      date: map['date'] as String,
      createdAt: map['createdAt'] as String,
    );
  }
}
