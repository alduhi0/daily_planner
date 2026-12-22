class WorkoutSet {
  final String id;
  final String sessionId;
  final int setNumber;
  final int reps;
  final double weight;
  final bool toFailure;

  WorkoutSet({
    required this.id,
    required this.sessionId,
    required this.setNumber,
    required this.reps,
    required this.weight,
    this.toFailure = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sessionId': sessionId,
      'setNumber': setNumber,
      'reps': reps,
      'weight': weight,
      'toFailure': toFailure ? 1 : 0,
    };
  }

  factory WorkoutSet.fromMap(Map<String, dynamic> map) {
    return WorkoutSet(
      id: map['id'] as String,
      sessionId: map['sessionId'] as String,
      setNumber: map['setNumber'] as int,
      reps: map['reps'] as int,
      weight: (map['weight'] as num).toDouble(),
      toFailure: (map['toFailure'] as int) == 1,
    );
  }
}
