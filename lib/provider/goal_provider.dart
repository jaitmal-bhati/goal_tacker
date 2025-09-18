import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:true_habit/provider/revision_provider.dart';

import '../main.dart';
import '../model/Goal.dart';
import '../model/SubGoal.dart';

class LeafInfo {
  final String id;
  final String fullPath; // Goal/SubGoal/SubGoal/...
  LeafInfo({required this.id, required this.fullPath});
}

class GoalProvider extends ChangeNotifier {
   final RevisionProvider _revisionProvider;
  List<Goal> _goals = [];
  late final Box<String> _goalsBox;
  List<Goal> get goals => _goals;

  GoalProvider(this._goalsBox, this._revisionProvider) {
    _loadGoalsFromHive();
  }
  void _loadGoalsFromHive() {
    if (_goalsBox.isEmpty) {
      _saveGoalsToHive();
    } else {
      _goals =
          _goalsBox.values.map((jsonString) {
            return Goal.fromJson(jsonDecode(jsonString));
          }).toList();
    }
    notifyListeners();
  }
  void _saveGoalsToHive() {
    _goalsBox.clear();
    for (var goal in _goals) {
      _goalsBox.put(goal.id, jsonEncode(goal.toJson()));
    }
  }
  void addGoal(Goal goal) {
    _goals.add(goal);
    _saveGoalsToHive();
    notifyListeners();
  }
  void updateGoal(Goal updatedGoal) {
    final index = _goals.indexWhere((goal) => goal.id == updatedGoal.id);
    if (index != -1) {
      _goals[index] = updatedGoal;
      _saveGoalsToHive();
      notifyListeners();
    }
  }
  void deleteGoal(String goalId) {
    _goals.removeWhere((goal) => goal.id == goalId);
    _saveGoalsToHive();
    notifyListeners();
  }
  void addSubGoal(String goalId, SubGoal subGoal, [String? parentSubGoalId]) {
    final goalIndex = _goals.indexWhere((g) => g.id == goalId);
    if (goalIndex == -1) return;

    if (parentSubGoalId == null) {
      _goals[goalIndex].subGoals.add(subGoal);
    } else {
      _addSubGoalRecursively(
        _goals[goalIndex].subGoals,
        parentSubGoalId,
        subGoal,
      );
    }
    _saveGoalsToHive();
    notifyListeners();
  }
  void _addSubGoalRecursively(
    List<SubGoal> subGoals,
    String parentId,
    SubGoal newSubGoal,
  )
  {
    for (var subGoal in subGoals) {
      if (subGoal.id == parentId) {
        subGoal.subGoals.add(newSubGoal);
        return;
      }
      if (subGoal.subGoals.isNotEmpty) {
        _addSubGoalRecursively(subGoal.subGoals, parentId, newSubGoal);
      }
    }}
  // void toggleSubGoalCompletion(String goalId, String subGoalId) {
  //   final goalIndex = _goals.indexWhere((g) => g.id == goalId);
  //   if (goalIndex == -1) return;
  //
  //   // Toggle the subgoal & update parent chain
  //   _toggleAndUpdateParents(
  //     _goals[goalIndex],
  //     _goals[goalIndex].subGoals,
  //     subGoalId,
  //   );
  //
  //   _saveGoalsToHive();
  //   notifyListeners();
  // }
  // bool _toggleAndUpdateParents(
  //   Goal goal,
  //   List<SubGoal> subGoals,
  //   String subGoalId,
  // ) {
  //   for (var subGoal in subGoals) {
  //     if (subGoal.id == subGoalId) {
  //       // ✅ Toggle current subgoal
  //       subGoal.isCompleted = !subGoal.isCompleted;
  //       subGoal.completedAt = subGoal.isCompleted ? DateTime.now() : null;
  //
  //       // After toggling → update parent recursively
  //       _updateParentCompletion(goal, subGoals);
  //       return true;
  //     }
  //
  //     if (subGoal.subGoals.isNotEmpty) {
  //       final found = _toggleAndUpdateParents(
  //         goal,
  //         subGoal.subGoals,
  //         subGoalId,
  //       );
  //       if (found) {
  //         // propagate upwards
  //         _updateParentCompletion(goal, subGoals);
  //         return true;
  //       }
  //     }
  //   }
  //   return false;
  // }
  void toggleSubGoalCompletion(
  String goalId,
  String subGoalId,
  void Function(String id, String title, DateTime completedAt)? onCompleted
)
  {
  final goalIndex = _goals.indexWhere((g) => g.id == goalId);
  if (goalIndex == -1) return;

  toggleAndUpdateSubGoal(
    _goals[goalIndex],
    _goals[goalIndex].subGoals,
    subGoalId,
    onCompleted,
  );

  _saveGoalsToHive();
  notifyListeners();
}
  bool toggleAndUpdateSubGoal(
  Goal goal,
  List<SubGoal> subGoals,
  String subGoalId,
  void Function(String id, String title, DateTime completedAt)? onCompleted,
)
  {
  final targetSubGoal = _findSubGoal(subGoals, subGoalId);
  if (targetSubGoal != null) {
    _toggleCompletion(targetSubGoal, onCompleted);
    _updateParentCompletion(goal, subGoals);
    return true;
  }
  return false;
}
  // Helper to find a nested sub-goal recursively
  SubGoal? _findSubGoal(List<SubGoal> subGoals, String subGoalId) {
  for (final subGoal in subGoals) {
    if (subGoal.id == subGoalId) {
      return subGoal;
    }
    if (subGoal.subGoals.isNotEmpty) {
      final found = _findSubGoal(subGoal.subGoals, subGoalId);
      if (found != null) {
        return found;
      }
    }
  }
  return null;
}

  // Helper to toggle a sub-goal's completion status
  void _toggleCompletion(
  SubGoal subGoal,
  void Function(String id, String title, DateTime completedAt)? onCompleted,
)
  {
    subGoal.isCompleted = !subGoal.isCompleted;
    subGoal.completedAt = subGoal.isCompleted ? DateTime.now() : null;

      if (subGoal.isCompleted && subGoal.completedAt != null && onCompleted != null) {
        onCompleted(subGoal.id, subGoal.title, subGoal.completedAt!);
          if(subGoal.subGoals.isEmpty){
            _revisionProvider.scheduleRevisionSeries(subGoal.id, subGoal.title);
          }
      }
  }
  void _updateParentCompletion(Goal goal, List<SubGoal> subGoals) {
    for (var subGoal in subGoals) {
      if (subGoal.subGoals.isNotEmpty) {
        // First update child levels
        _updateParentCompletion(goal, subGoal.subGoals);

        // ✅ If all children are complete → mark this parent as complete
        if (subGoal.subGoals.every((sg) => sg.isCompleted)) {
          subGoal.isCompleted = true;
          subGoal.completedAt ??= DateTime.now();
        } else {
          subGoal.isCompleted = false;
          subGoal.completedAt = null;
        }
      }
    }

    // ✅ Finally, check if all top-level subgoals are complete → then mark the Goal complete
    if (goal.subGoals.isNotEmpty &&
        goal.subGoals.every((sg) => sg.isCompleted)) {
      goal.isCompleted = true;
    } else {
      goal.isCompleted = false;
    }
  }

  void deleteSubGoal(String goalId, String subGoalId)
  {
    final goalIndex = _goals.indexWhere((g) => g.id == goalId);
    if (goalIndex == -1) return;

    _deleteSubGoalRecursively(_goals[goalIndex].subGoals, subGoalId);
    _saveGoalsToHive();
    notifyListeners();
  }
  void _deleteSubGoalRecursively(List<SubGoal> subGoals, String subGoalId) {
    subGoals.removeWhere((subGoal) => subGoal.id == subGoalId);

    for (var subGoal in subGoals) {
      if (subGoal.subGoals.isNotEmpty) {
        _deleteSubGoalRecursively(subGoal.subGoals, subGoalId);
      }
    }
  }

  //* ----------- EXTENSIONS FOR TIMER AND ANALYTICS --------------

  dynamic findLeafById(String id) {
  dynamic search(dynamic node) {
    if (node.id == id) return node;
    if (node.subGoals != null) {
      for (final sg in node.subGoals) {
        final found = search(sg);
        if (found != null) return found;
      }
    }
    return null;
  }
  for (final goal in _goals) {
    final found = search(goal);
    if (found != null) return found;
  }
  return null;
}
  bool isLeafCompleted(String id) {
  final leaf = findLeafById(id);
  if (leaf == null) return false;
  return leaf.isCompleted == true;
}
  double getTimeSpentForLeaf(String id) {
  double? find(List<SubGoal> subGoals) {
    for (final sg in subGoals) {
      if (sg.id == id) return sg.timeSpentOnIt;
      final found = find(sg.subGoals);
      if (found != null) return found;
    }
    return null;
  }
  for (final goal in _goals) {
    if (goal.id == id) return goal.timeSpentOnIt;
    final found = find(goal.subGoals);
    if (found != null) return found;
  }
  return 0.0;
}
  // Add time to a leaf node (goal/subgoal) by id
  void addTimeToLeaf(String id, Duration duration) {
    bool update(List<SubGoal> subGoals) {
      for (final sg in subGoals) {
        if (sg.id == id) {
          sg.timeSpentOnIt += duration.inMinutes;
          _saveGoalsToHive();
          notifyListeners();
          return true;
        }
        if (update(sg.subGoals)) return true;
      }
      return false;
    }
    for (final goal in _goals) {
      if (goal.id == id) {
        goal.timeSpentOnIt += duration.inMinutes;
        _saveGoalsToHive();
        notifyListeners();
        return;
      }
      if (update(goal.subGoals)) return;
    }
  }

  /// Get all (not complated) leaf nodes with their full path
  List<LeafInfo> getLeafFullPathsNotComplated() {
    List<LeafInfo> result = [];
    void traverseSubGoals(List<SubGoal> subGoals, String pathPrefix) {
      for (final sg in subGoals) {
        final path = '$pathPrefix/${sg.title}';
        if (sg.subGoals.isEmpty && !sg.isCompleted) {
          result.add(LeafInfo(id: sg.id, fullPath: path));
        } else {
          traverseSubGoals(sg.subGoals, path);
        }
      }
    }
    for (final goal in _goals) {
      if (goal.subGoals.isEmpty && !goal.isCompleted) {
        result.add(LeafInfo(id: goal.id, fullPath: goal.title));
      } else {
        traverseSubGoals(goal.subGoals, goal.title);
      }
    }
    return result;
  }

  /// Get all leaf nodes with their full path
   List<LeafInfo> getLeafFullPaths() {
    List<LeafInfo> result = [];
    void traverseSubGoals(List<SubGoal> subGoals, String pathPrefix) {
      for (final sg in subGoals) {
        final path = '$pathPrefix/${sg.title}';
        if (sg.subGoals.isEmpty ) {
          result.add(LeafInfo(id: sg.id, fullPath: path));
        } else {
          traverseSubGoals(sg.subGoals, path);
        }
      }
    }
    for (final goal in _goals) {
      if (goal.subGoals.isEmpty ) {
        result.add(LeafInfo(id: goal.id, fullPath: goal.title));
      } else {
        traverseSubGoals(goal.subGoals, goal.title);
      }
    }
    return result;
  }
  /// Use this after restoring logs or batch update, to put the sum of logs into the property

  //*------------------ Analytics methods----------------*//

  // 1. Get a list of titles of all goals/subgoals without subgoals (leaf nodes)
  List<String> getGoalWithoutSubgoalTitles() {
    List<String> result = [];

    void collectLeafTitles(List<SubGoal> subGoals) {
      for (final subGoal in subGoals) {
        if (subGoal.subGoals.isEmpty) {
          result.add(subGoal.title);
        } else {
          collectLeafTitles(subGoal.subGoals);
        }
      }
    }

    for (final goal in _goals) {
      if (goal.subGoals.isEmpty) {
        result.add(goal.title);
      } else {
        collectLeafTitles(goal.subGoals);
      }
    }

    return result;
  }

  /// 2. Get the count of goals/subgoals without subgoals (leaf nodes)
  int getGoalWithoutSubgoalCount() {
    return getGoalWithoutSubgoalTitles().length;
  }

  /// 3. Returns the titles of all completed leaf goals and subgoals.
  List<String> getCompletedLeafTitles() {
    List<String> result = [];

    void collectCompletedLeafSubGoals(List<SubGoal> subGoals) {
      for (final subGoal in subGoals) {
        if (subGoal.subGoals.isEmpty && subGoal.isCompleted) {
          result.add(subGoal.title);
        } else {
          collectCompletedLeafSubGoals(subGoal.subGoals);
        }
      }
    }

    for (final goal in _goals) {
      if (goal.subGoals.isEmpty && goal.isCompleted) {
        result.add(goal.title);
      } else {
        collectCompletedLeafSubGoals(goal.subGoals);
      }
    }

    return result;
  }

  /// return MainGoal completed subgoal / total subgoal
  List<String> getTopLevelGoalProgress() {
  final List<String> progressList = [];

  for (final mainGoal in goals) {
    // Count total level-1 sub-goals
    final totalSubGoals = mainGoal.subGoals.length;
    // count goal progress in %
    final progress = (mainGoal.progress*100).toStringAsFixed(0);
    // count total marks of goal
    final marks = mainGoal.marks;
    // Count completed level-1 sub-goals
    final completedSubGoals = mainGoal.subGoals.where((subGoal) => subGoal.isCompleted).length;

    // Format the output string
    final progressString = '${mainGoal.title.capitalize()} => Subgoals ($completedSubGoals / $totalSubGoals , $progress%) => Marks $marks';

    progressList.add(progressString);
  }

  return progressList;
}

  //*|||||||||||||||||||||<<<<<IMPORTANT>>>>>||||||||||||||||||||||||||||||

  List<String> get totalGoalsTitles => getGoalWithoutSubgoalTitles();

  ///return MainGoal completed subgoal / total subgoal
  List<String> get mainGoalCompletionWithSubgoal => getTopLevelGoalProgress();
  int get completedGoal => getCompletedLeafTitles().length;

  int get totalGoals => getGoalWithoutSubgoalCount();

  int get totalMainGoals => _goals.length;

  int get completedMainGoals =>
      _goals.where((g) => g.isCompleted || g.progress == 1.0).length;

  double get averageProgress {
    if (_goals.isEmpty) return 0;
    return _goals.map((g) => g.progress).reduce((a, b) => a + b) /
        _goals.length;
  }

  Map<GoalPriority, int> get goalsByPriority {
    Map<GoalPriority, int> priorityCount = {};
    for (var goal in _goals) {
      priorityCount[goal.priority] = (priorityCount[goal.priority] ?? 0) + 1;
    }
    return priorityCount;
  }


  /// --- Data Import/Export Methods ---

  // Exports all goals to JSON format
  Map<String, dynamic> exportData() {
    return {
      'version': '1.0',
      'exportDate': DateTime.now().toIso8601String(),
      'totalGoals': _goals.length,
      'goals': _goals.map((goal) => goal.toJson()).toList(),
      //'logs': logs?.map((log) => log.toJson()).toList(),
    };
  }

  /// Imports goals from JSON data
  /// Returns true if successful, false otherwise
  Future<bool> importData(
  Map<String, dynamic> data,
  //TimerProvider timerProvider,
  {bool mergeData = true,}
) async
  {
  try
  {
    // Validate data structure
    if (!data.containsKey('goals') || data['goals'] is! List) {
      return false;
    }

    List<Goal> importedGoals = [];

    // Parse goals from JSON
    for (var goalJson in data['goals']) {
      try {
        final goal = Goal.fromJson(goalJson);
        importedGoals.add(goal);
      } catch (e) {
        // Skip invalid goal entries
        continue;
      }
    }


    if (importedGoals.isEmpty) {
      return false;
    }

    // Handle merge vs replace
    if (mergeData) {
      // Merge: Add imported goals to existing ones, avoiding duplicates by ID
      final existingIds = _goals.map((g) => g.id).toSet();
      final newGoals = importedGoals.where((g) => !existingIds.contains(g.id)).toList();
      _goals.addAll(newGoals);
    } else {
      // Replace: Clear existing goals and add imported ones
      _goals.clear();
      _goals.addAll(importedGoals);
    }

    _saveGoalsToHive();
    notifyListeners();
    return true;
  } catch (e) {
    return false;
  }
}

  /// Creates a backup of current data
  Future<String?> createBackup() async {
    try {
      final data = exportData();
      final jsonString = jsonEncode(data);

      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'goal_tracker_backup_$timestamp.json';
      final file = File('${directory.path}/$fileName');

      await file.writeAsString(jsonString);
      return file.path;
    } catch (e) {
      return null;
    }
  }

  /// Gets backup statistics
  Map<String, dynamic> getBackupStats() {
    final data = exportData();
    final completedGoals =
        _goals.where((g) => g.isCompleted || g.progress == 1.0).length;

    return {
      'totalGoals': totalMainGoals,
      'completedGoals': completedGoals,
      'averageProgress': averageProgress,
      'exportDate': data['exportDate'],
      'dataSize': jsonEncode(data).length,
    };
  }
}