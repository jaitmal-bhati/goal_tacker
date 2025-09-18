class SubGoal {
  String id;
  String title;
  String description;
  String marks;
  bool isCompleted;
  DateTime createdAt;
  DateTime? completedAt;
  double timeSpentOnIt; // in minutes
  List<SubGoal> subGoals;

  SubGoal({
    required this.marks,
    required this.id,
    required this.title,
    required this.description,
    this.isCompleted = false,
    required this.createdAt,
    this.completedAt,
    this.timeSpentOnIt = 0.0,
    List<SubGoal>? subGoals,
  }) : subGoals = subGoals ?? [];

  double get progress {
    if (subGoals.isEmpty) return isCompleted ? 1.0 : 0.0;

    double totalProgress = 0.0;
    for (var subGoal in subGoals) {
      totalProgress += subGoal.progress;
    }
    return subGoals.isEmpty ? (isCompleted ? 1.0 : 0.0) : totalProgress / subGoals.length;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'marks':marks,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'timeSpentOnIt': timeSpentOnIt,
      'subGoals': subGoals.map((sg) => sg.toJson()).toList(),
    };
  }

  factory SubGoal.fromJson(Map<String, dynamic> json) {
    return SubGoal(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      marks: json['marks'],
      isCompleted: json['isCompleted'],
      createdAt: DateTime.parse(json['createdAt']),
      completedAt: json['completedAt'] != null ? DateTime.parse(json['completedAt']) : null,
      timeSpentOnIt: (json['timeSpentOnIt'] ?? 0.0) is int
          ? (json['timeSpentOnIt'] ?? 0).toDouble()
          : (json['timeSpentOnIt'] ?? 0.0),
      subGoals: (json['subGoals'] as List).map((sg) => SubGoal.fromJson(sg)).toList(),
    );
  }
}