class ChallengeTask {
  final String id;
  final String challengeId;
  final String title;
  final bool hasTime;
  final String? time; // HH:mm

  ChallengeTask({
    required this.id,
    required this.challengeId,
    required this.title,
    this.hasTime = false,
    this.time,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'challengeId': challengeId,
      'title': title,
      'hasTime': hasTime ? 1 : 0,
      'time': time,
    };
  }

  factory ChallengeTask.fromMap(Map<String, dynamic> map) {
    return ChallengeTask(
      id: map['id'] as String,
      challengeId: map['challengeId'] as String,
      title: map['title'] as String,
      hasTime: (map['hasTime'] as int) == 1,
      time: map['time'] as String?,
    );
  }
}

class Challenge {
  final String id;
  final String name;
  final int totalDays;
  final String startDate; // yyyy-MM-dd
  final String createdAt;
  final bool archived;

  Challenge({
    required this.id,
    required this.name,
    required this.totalDays,
    required this.startDate,
    required this.createdAt,
    this.archived = false,
  });

  DateTime get start => DateTime.parse(startDate);
  DateTime get end => start.add(Duration(days: totalDays - 1));

  int dayIndexFor(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    final s = DateTime(start.year, start.month, start.day);
    return d.difference(s).inDays; // 0-based
  }

  bool includesDate(DateTime date) {
    final idx = dayIndexFor(date);
    return idx >= 0 && idx < totalDays;
  }

  int get currentDayNumber {
    final idx = dayIndexFor(DateTime.now());
    if (idx < 0) return 0;
    if (idx >= totalDays) return totalDays;
    return idx + 1;
  }

  bool get isFinished => dayIndexFor(DateTime.now()) >= totalDays;

  Challenge copyWith({bool? archived}) {
    return Challenge(
      id: id,
      name: name,
      totalDays: totalDays,
      startDate: startDate,
      createdAt: createdAt,
      archived: archived ?? this.archived,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'totalDays': totalDays,
      'startDate': startDate,
      'createdAt': createdAt,
      'archived': archived ? 1 : 0,
    };
  }

  factory Challenge.fromMap(Map<String, dynamic> map) {
    return Challenge(
      id: map['id'] as String,
      name: map['name'] as String,
      totalDays: map['totalDays'] as int,
      startDate: map['startDate'] as String,
      createdAt: map['createdAt'] as String,
      archived: (map['archived'] as int) == 1,
    );
  }
}
