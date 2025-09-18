import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../model/revision.dart';


class RevisionProvider with ChangeNotifier {
  final Box _revisionBox;
  List<Revision> _revisions = [];
  RevisionProvider(this._revisionBox) {
    _loadRevisionsFromHive();
  }
  List<Revision> get revisions => _revisions;

  /// Load all revisions from Hive when provider is created
  void _loadRevisionsFromHive() {
    _revisions = _revisionBox.values
        .map((e) => Revision.fromJson(jsonDecode(e)))
        .toList();
    notifyListeners();
  }


  /// Check if a revision is already scheduled for the given goal/sub-goal ID.
  bool _isRevisionScheduledForGoal(String goalId) {
  return _revisions.any((revision) => revision.goalId == goalId);
  }
  /// schedule revisions for a goal
  void scheduleRevisionSeries(String goalId, String goalTitle) {

     // Check if a revision is already scheduled for this goal ID
  if (_isRevisionScheduledForGoal(goalId)) {
    return; // Exit the function to prevent duplicate scheduling
  }

 // final dayGaps = [1,2, 4, 7, 15, 30,60,90,120,150,180,210,240,270,300,330,360,390];
  final dayGaps = [1,2, 4, 7, 15];
   final now = DateTime.now();

  for (final dayGap in dayGaps) {
    final scheduledDate = now.add(Duration(days: dayGap));
    final newRevision = Revision(
      id: const Uuid().v4(), // Remember to import uuid
      goalId: goalId, // Link the revision to the goal
      title: 'Revise: $goalTitle (Day $dayGap)',
      scheduledDate: scheduledDate,
      status: _getStatusForDate(scheduledDate),
      isCompleted: false,
    );

    addRevision(newRevision); // Use the existing addRevision function
  }
}

  /// Save all revisions back to Hive
  void _saveRevisionsToHive() {
    _revisionBox.clear();
    for (var rev in _revisions) {
      _revisionBox.put(rev.id, jsonEncode(rev.toJson()));
    }
  }

  /// Add new revision
  void addRevision(Revision revision) {
    _revisions.add(revision);
    _saveRevisionsToHive();
    notifyListeners();
  }

  /// Update existing revision
  void updateRevision(Revision updated) {
    final index = _revisions.indexWhere((rev) => rev.id == updated.id);
    if (index != -1) {
      _revisions[index] = updated;
      _saveRevisionsToHive();
      notifyListeners();
    }
  }

  /// Delete revision by id
  void deleteRevision(String id) {
    _revisions.removeWhere((rev) => rev.id == id);
    _saveRevisionsToHive();
    notifyListeners();
  }

  /// Toggle completion + update status
  void toggleCompletion(String id) {
    final index = _revisions.indexWhere((rev) => rev.id == id);
    if (index != -1) {
      final rev = _revisions[index];
      rev.isCompleted = !rev.isCompleted;
      rev.status = rev.isCompleted
          ? RevisionStatus.completed
          : _getStatusForDate(rev.scheduledDate);
      _revisions[index] = rev;
      _saveRevisionsToHive();
      notifyListeners();
    }
  }

  // Filter revisions by status
  List<Revision> filterByStatus(RevisionStatus status) {
    if(status == RevisionStatus.all){
      return _revisions;
    }
    return _revisions.where((rev) => rev.status == status).toList();
  }


  /// Helper to calculate correct status from date
  RevisionStatus _getStatusForDate(DateTime date) {
    final now = DateTime.now();
    if (date.isBefore(DateTime(now.year, now.month, now.day))) {
      return RevisionStatus.overdue;
    } else if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return RevisionStatus.dueToday;
    } else {
      return RevisionStatus.upcoming;
    }
  }
}
