class Exercise {
  final String id;
  final String name;
  final String createdAt;
  final bool archived;

  Exercise({
    required this.id,
    required this.name,
    required this.createdAt,
    this.archived = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'createdAt': createdAt,
      'archived': archived ? 1 : 0,
    };
  }

  factory Exercise.fromMap(Map<String, dynamic> map) {
    return Exercise(
      id: map['id'] as String,
      name: map['name'] as String,
      createdAt: map['createdAt'] as String,
      archived: (map['archived'] as int) == 1,
    );
  }
}
