import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../main.dart';

import '../../model/Goal.dart';
import '../../model/SubGoal.dart';
import '../../provider/goal_provider.dart';
import '../add_goal_dailog.dart';

class GoalListView extends StatelessWidget {
  const GoalListView({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer<GoalProvider>(
      builder: (context, goalProvider, child) {
        if (goalProvider.goals.isEmpty) {
          return _buildEmptyState(context);
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: goalProvider.goals.length,
          itemBuilder: (context, index) {
            if (index >= goalProvider.goals.length) return const SizedBox();
            final goal = goalProvider.goals[index];
            return Card(
              child: _buildGoalTile(context, goal, goalProvider, index),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.topic_outlined,
              size: 64,
              color: theme.colorScheme.primary.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No goals yet!',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the + button to create your first goal',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalTile(
    BuildContext context,
    Goal goal,
    GoalProvider goalProvider,
    int index,
  ) {
    final theme = Theme.of(context);
    final isCompleted = goal.isCompleted || goal.progress == 1.0;

    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 300 + (index * 100)),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 50 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: ExpansionTile(
                  key: PageStorageKey(goal.id),
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  childrenPadding: const EdgeInsets.symmetric(horizontal: 16),
                  leading: _buildPriorityIndicator(goal.priority, theme),
                  title: Text(
                    goal.title  ,
                    style: TextStyle(
                      decoration:
                          isCompleted ? TextDecoration.lineThrough : null,
                      fontWeight: isCompleted ? FontWeight.w100 : FontWeight.bold,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      _buildGoalMetrics(context, goal),
                      const SizedBox(height: 12),
                      _buildProgressBar(context, goal.progress),
                    ],
                  ),
                  trailing: _buildDeteleButton(context, goal, goalProvider),
                  children: [_buildSubGoalSection(context, goal, goalProvider)],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPriorityIndicator(GoalPriority priority, ThemeData theme) {
    Color color;
    IconData icon;

    switch (priority) {
      case GoalPriority.high:
        color = theme.colorScheme.error;
        icon = Icons.circle;
        break;
      case GoalPriority.medium:
        color = theme.colorScheme.onError;
        icon = Icons.circle;
        break;
      case GoalPriority.low:
        color = theme.colorScheme.onSecondary;
        icon = Icons.circle;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }

  Widget _buildGoalMetrics(BuildContext context, Goal goal) {
    final theme = Theme.of(context);

    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: [
        _buildMetricChip(
          context,
          Icons.onetwothree_sharp,
          '${(goal.marks )}',
          theme.colorScheme.primary,
        ),
        _buildMetricChip(
          context,
          Icons.trending_up,
          '${(goal.progress * 100).toStringAsFixed(0)}%',
          theme.colorScheme.primary,
        ),

        _buildMetricChip(
          context,
          Icons.schedule,
          goal.daysLeft >= 0 ? '${goal.daysLeft}d left' : 'Overdue',
          goal.daysLeft < 30
              ? theme.colorScheme.error
              : goal.daysLeft < 60
              ? theme.colorScheme.onError
              : theme.colorScheme.onSecondary,
        ),
        _buildMetricChip(
          context,
          Icons.task_alt,
          '${goal.subGoals.length} tasks',
          theme.colorScheme.primary,
        ),
      ],
    );
  }

  Widget _buildMetricChip(
    BuildContext context,
    IconData icon,
    String label,
    Color color,
  ) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(BuildContext context, double progress) {
    final theme = Theme.of(context);

    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 800),
      tween: Tween(begin: 0.1, end: progress),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Container(
          height: 6,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3),
            color: theme.colorScheme.primary.withOpacity(0.2),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: value,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.secondary,
                    theme.colorScheme.primary,
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDeteleButton(
    BuildContext context,
    Goal goal,
    GoalProvider goalProvider,
  ) {
    final theme = Theme.of(context);

    return IconButton(
      onPressed: () {
        _showDeleteConfirmation(context, goal, goalProvider);
      },
      icon: Icon(Icons.delete_forever, color: theme.colorScheme.error),
    );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    Goal goal,
    GoalProvider goalProvider,
  )
  {
    final theme = Theme.of(context);
    final isNotEmpty = goal.subGoals.isNotEmpty;
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color:
                      !isNotEmpty
                          ? theme.colorScheme.error
                          : theme.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Text(!isNotEmpty ? 'Delete Goal' : "Can't Delete Goal"),
              ],
            ),
            content: Text(
              !isNotEmpty
                  ? 'Are you sure you want to delete "${goal.title}" ? '
                      '\nThis action cannot be undone.'
                  : " '${goal.title}' can't delete because this goal have childs. "
                      "Delete them first to delete '${goal.title}'.",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              if (!isNotEmpty) ...[
                ElevatedButton(
                  onPressed: () {
                    goalProvider.deleteGoal(goal.id);
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.error,
                    foregroundColor: theme.colorScheme.onError,
                  ),
                  child: const Text('Delete'),
                ),
              ],
            ],
          ),
    );
  }

  Widget _buildSubGoalSection(
    BuildContext context,
    Goal goal,
    GoalProvider goalProvider,
  ) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Sub-Goals',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton.icon(
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Sub-Goal'),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AddGoalDialog(parentGoalId: goal.id);
                    },
                  );
                },
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (goal.subGoals.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: theme.colorScheme.outline.withOpacity(0.2),
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.task_alt,
                    size: 32,
                    color: theme.colorScheme.onSurface.withOpacity(0.4),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No sub-goals yet',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            )
          else
            _buildSubGoalTree(context, goal.id, goal.subGoals, goalProvider, 0),
        ],
      ),
    );
  }

  Widget _buildSubGoalTree(
    BuildContext context,
    String mainGoalId,
    List<SubGoal> subGoals,
    GoalProvider goalProvider,
    int level,
  ) {
    if (subGoals.isEmpty) return const SizedBox.shrink();

    return Column(
      children:
          subGoals.asMap().entries.map((entry) {
            final index = entry.key;
            final subGoal = entry.value;

            return TweenAnimationBuilder<double>(
              duration: Duration(milliseconds: 200 + (index * 100)),
              tween: Tween(begin: 0.0, end: 1.0),
              builder: (context, value, child) {
                return Transform.translate(
                  offset: Offset(20 * (1 - value), 0),
                  child: Opacity(
                    opacity: value,
                    child: _buildSubGoalTile(
                      context,
                      mainGoalId,
                      subGoal,
                      goalProvider,
                      level,
                    ),
                  ),
                );
              },
            );
          }).toList(),
    );
  }

  Widget _buildSubGoalTile(
    BuildContext context,
    String mainGoalId,
    SubGoal subGoal,
    GoalProvider goalProvider,
    int level,
  ) {
    final theme = Theme.of(context);

    return Container(
      margin: EdgeInsets.only(left: level * 8.0, bottom: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outline.withOpacity(0.2)),
      ),
      child: ExpansionTile(
        key: PageStorageKey(subGoal.id),
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        childrenPadding: const EdgeInsets.symmetric(horizontal: 12),
        leading: Container(
          width: 4,
          height: 40,
          decoration: BoxDecoration(
            color:
                subGoal.isCompleted
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outline.withOpacity(0.3),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        title: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 200),
          style:
              theme.textTheme.titleMedium?.copyWith(
                decoration:
                    subGoal.isCompleted ? TextDecoration.lineThrough : null,
                color:
                    subGoal.isCompleted
                        ? theme.colorScheme.onSurface.withOpacity(0.6)
                        : theme.colorScheme.onSurface,
              ) ??
              const TextStyle(),
          child: Text('${subGoal.title} (${subGoal.marks})m'),
        ),
        subtitle: Text(
          subGoal.description,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.7),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              duration: const Duration(milliseconds: 200),
              scale: subGoal.isCompleted ? 1.2 : 1.0,
              child: IconButton(
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    subGoal.isCompleted
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    key: ValueKey(subGoal.isCompleted),
                    color:
                        subGoal.isCompleted
                            ? theme.colorScheme.primary
                            : theme.colorScheme.outline,
                  ),
                ),
                onPressed: () {
                  final goalProvider = Provider.of<GoalProvider>(
                    context,
                    listen: false,
                  );
                  // final revisionProvider = Provider.of<RevisionProvider>(context, listen: false);

                  goalProvider.toggleSubGoalCompletion(mainGoalId, subGoal.id, (
                    id,
                    title,
                    completedAt,
                  ) {
                    // final revs = generateRevisionsForCompletion(id, title, completedAt);
                    // revisionProvider.addRevisions(revs);
                  });
                },
              ),
            ),
            IconButton(
              icon: Icon(
                Icons.delete_outline,
                color: theme.colorScheme.error.withOpacity(0.7),
              ),
              onPressed: () {
                _showSubGoalDeleteConfirmation(
                  context,
                  mainGoalId,
                  subGoal,
                  goalProvider,
                );
              },
            ),
          ],
        ),
        children: [
          if (level < 2)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  icon: const Icon(Icons.add, size: 16),
                  label: Text('Add Nested Sub-Goal (Level ${level + 2})'),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return AddGoalDialog(
                          parentGoalId: mainGoalId,
                          parentSubGoalId: subGoal.id,
                        );
                      },
                    );
                  },
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                  ),
                ),
              ),
            ),
          if (subGoal.subGoals.isNotEmpty)
            _buildSubGoalTree(
              context,
              mainGoalId,
              subGoal.subGoals,
              goalProvider,
              level + 1,
            ),
        ],
      ),
    );
  }

  void _showSubGoalDeleteConfirmation(
    BuildContext context,
    String mainGoalId,
    SubGoal subGoal,
    GoalProvider goalProvider,
  ) {
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(width: 12),
                const Text('Delete Sub-Goal'),
              ],
            ),
            content: Text(
              'Are you sure you want to delete "${subGoal.title}"?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  goalProvider.deleteSubGoal(mainGoalId, subGoal.id);
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.error,
                  foregroundColor: theme.colorScheme.onError,
                ),
                child: const Text('Delete'),
              ),
            ],
          ),
    );
  }
}
