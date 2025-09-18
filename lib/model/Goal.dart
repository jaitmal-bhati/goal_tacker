import '../main.dart';
import 'SubGoal.dart';

class Goal {
  String id;
  String title;
  String? description;
  String marks;
  DateTime createdAt;
  DateTime? targetDate;
  GoalPriority priority;
  bool isCompleted;
  DateTime? completedAt;
  double timeSpentOnIt; // in minutes
  List<SubGoal> subGoals;

  Goal({
    required this.id,
    required this.title,
    this.description,
    required this.marks,
    required this.createdAt,
    this.targetDate,
    required this.priority,
    this.isCompleted = false,
    this.completedAt,
    this.timeSpentOnIt = 0.0,
    List<SubGoal>? subGoals,
  }) : subGoals = subGoals ?? [];

  Goal copyWith({
    String? id,
    String? title,
    String? description,
    String? marks,
    DateTime? createdAt,
    DateTime? targetDate,
    GoalPriority? priority,
    List<SubGoal>? subGoals,
    bool? isCompleted,
    DateTime? completedAt,
    double? timeSpentOnIt,
  }) {
    return Goal(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      marks: marks ?? this.marks,
      createdAt: createdAt ?? this.createdAt,
      targetDate: targetDate ?? this.targetDate,
      priority: priority ?? this.priority,
      subGoals: subGoals ?? this.subGoals,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      timeSpentOnIt: timeSpentOnIt ?? this.timeSpentOnIt,
    );
  }

  double get progress {
    if (subGoals.isEmpty) return isCompleted ? 1.0 : 0.0;

    double totalProgress = 0.0;
    for (var subGoal in subGoals) {
      totalProgress += subGoal.progress;
    }
    return subGoals.isEmpty ? 0.0 : totalProgress / subGoals.length;
  }

  int get daysLeft {
    if (targetDate == null) return 30;
    return targetDate!.difference(DateTime.now()).inDays;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'marks':marks,
      'createdAt': createdAt.toIso8601String(),
      'targetDate': targetDate?.toIso8601String(),
      'priority': priority.index,
      'isCompleted': isCompleted,
      'completedAt': completedAt?.toIso8601String(),
      'timeSpentOnIt': timeSpentOnIt,
      'subGoals': subGoals.map((sg) => sg.toJson()).toList(),
    };
  }

  factory Goal.fromJson(Map<String, dynamic> json) {
    return Goal(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      marks: json['marks'],
      createdAt: DateTime.parse(json['createdAt']),
      targetDate: json['targetDate'] != null ? DateTime.parse(json['targetDate']) : null,
      priority: GoalPriority.values[json['priority']],
      isCompleted: json['isCompleted'],
      completedAt: json['completedAt'] != null ? DateTime.parse(json['completedAt']) : null,
      timeSpentOnIt: (json['timeSpentOnIt'] ?? 0.0) is int
          ? (json['timeSpentOnIt'] ?? 0).toDouble()
          : (json['timeSpentOnIt'] ?? 0.0),
      subGoals: (json['subGoals'] as List).map((sg) => SubGoal.fromJson(sg)).toList(),
    );
  }
}