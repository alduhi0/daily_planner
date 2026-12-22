class ChallengeLog {
  final String id;
  final String taskId;
  final String date; // yyyy-MM-dd
  final bool done;

  ChallengeLog({
    required this.id,
    required this.taskId,
    required this.date,
    required this.done,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'taskId': taskId,
      'date': date,
      'done': done ? 1 : 0,
    };
  }

  factory ChallengeLog.fromMap(Map<String, dynamic> map) {
    return ChallengeLog(
      id: map['id'] as String,
      taskId: map['taskId'] as String,
      date: map['date'] as String,
      done: (map['done'] as int) == 1,
    );
  }
}
