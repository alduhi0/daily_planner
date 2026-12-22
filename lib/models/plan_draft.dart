class PlanDraft {
  final String id;
  final String name;
  final int days;
  final String createdAt;

  PlanDraft({
    required this.id,
    required this.name,
    required this.days,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'days': days,
      'createdAt': createdAt,
    };
  }

  factory PlanDraft.fromMap(Map<String, dynamic> map) {
    return PlanDraft(
      id: map['id'] as String,
      name: map['name'] as String,
      days: map['days'] as int,
      createdAt: map['createdAt'] as String,
    );
  }
}

enum PlanItemResult { unset, achieved, notAchieved }

class PlanDraftItem {
  final String id;
  final String draftId;
  final String title;
  final String? goal;
  final PlanItemResult result;

  PlanDraftItem({
    required this.id,
    required this.draftId,
    required this.title,
    this.goal,
    this.result = PlanItemResult.unset,
  });

  PlanDraftItem copyWith({
    String? title,
    String? goal,
    bool clearGoal = false,
    PlanItemResult? result,
  }) {
    return PlanDraftItem(
      id: id,
      draftId: draftId,
      title: title ?? this.title,
      goal: clearGoal ? null : (goal ?? this.goal),
      result: result ?? this.result,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'draftId': draftId,
      'title': title,
      'goal': goal,
      'result': result.name,
    };
  }

  factory PlanDraftItem.fromMap(Map<String, dynamic> map) {
    return PlanDraftItem(
      id: map['id'] as String,
      draftId: map['draftId'] as String,
      title: map['title'] as String,
      goal: map['goal'] as String?,
      result: PlanItemResult.values.firstWhere(
        (r) => r.name == map['result'],
        orElse: () => PlanItemResult.unset,
      ),
    );
  }
}
