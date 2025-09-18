import 'package:flutter/material.dart';

enum RevisionStatus { overdue, dueToday, completed,upcoming,  all }

class Revision {
  String id;
  String goalId; // link back to Goal or SubGoal
  String title;
  DateTime scheduledDate;
  RevisionStatus status;
  bool isCompleted;

  Revision({
    required this.id,
    required this.goalId,
    required this.title,
    required this.scheduledDate,
    this.status = RevisionStatus.upcoming,
    this.isCompleted = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'goalId': goalId,
      'title': title,
      'scheduledDate': scheduledDate.toIso8601String(),
      'status': status.index,
      'isCompleted': isCompleted,
    };
  }

  factory Revision.fromJson(Map<String, dynamic> json) {
    return Revision(
      id: json['id'],
      goalId: json['goalId'],
      title: json['title'],
      scheduledDate: DateTime.parse(json['scheduledDate']),
      status: RevisionStatus.values[json['status']],
      isCompleted: json['isCompleted'],
    );
  }
}