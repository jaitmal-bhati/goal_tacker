import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../main.dart';
import '../../provider/goal_provider.dart';

class AnalyticsView extends StatelessWidget {
  const AnalyticsView({super.key});

  @override
  Widget build(BuildContext context) {
    final goalProvider = Provider.of<GoalProvider>(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          _buildOverallAnalytics(context, goalProvider),
          const SizedBox(height: 24),
          _buildPriorityAnalytics(context, goalProvider),
          const SizedBox(height: 5),
          _buildGoalCompletionOverview(context, goalProvider),

        ],
      ),
    );
  }

  Color _getPriorityColor(GoalPriority priority, ThemeData theme) {
    switch (priority) {
      case GoalPriority.high:
        return theme.colorScheme.error;
      case GoalPriority.medium:
        return theme.colorScheme.onError;
      case GoalPriority.low:
        return theme.colorScheme.onSecondary;
    }
  }

  Widget _buildOverallAnalytics(
    BuildContext context,
    GoalProvider goalProvider,
  ) {
    final theme = Theme.of(context);

    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 800),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.scale(
          scale: 0.8 + (0.2 * value),
          child: Opacity(
            opacity: value,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    theme.colorScheme.primary,
                    theme.colorScheme.secondary,
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: theme.colorScheme.primary.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    'Overall Progress',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: theme.colorScheme.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(
                        child: _buildAnalyticsCard(
                          context,
                          Icons.storage_outlined,
                          goalProvider.totalGoals.toString(),
                          'Total Topic',
                          theme.colorScheme.onPrimary,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 50,
                        color: theme.colorScheme.onPrimary.withOpacity(0.3),
                      ),
                      Expanded(
                        child: _buildAnalyticsCard(
                          context,
                          Icons.check_circle,
                          goalProvider.completedGoal.toString(),
                          'Completed Topic',
                          theme.colorScheme.onPrimary,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 50,
                        color: theme.colorScheme.onPrimary.withOpacity(0.3),
                      ),
                      Expanded(
                        child: _buildAnalyticsCard(
                          context,
                          Icons.topic,
                          goalProvider.totalMainGoals.toString(),
                          'Total Chapter',
                          theme.colorScheme.onPrimary,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 50,
                        color: theme.colorScheme.onPrimary.withOpacity(0.3),
                      ),
                      Expanded(
                        child: _buildAnalyticsCard(
                          context,
                          Icons.check_circle,
                          goalProvider.completedMainGoals.toString(),
                          'Completed Chapter',
                          theme.colorScheme.onPrimary,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 50,
                        color: theme.colorScheme.onPrimary.withOpacity(0.3),
                      ),
                      Expanded(
                        child: _buildAnalyticsCard(
                          context,
                          Icons.trending_up,
                          '${(goalProvider.averageProgress * 100).toStringAsFixed(0)}%',
                          'Average',
                          theme.colorScheme.onPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnalyticsCard(
    BuildContext context,
    IconData icon,
    String value,
    String label,
    Color color,
  ) {
    return Column(
      children: [
        Icon(size: 30, icon, color: color),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildPriorityAnalytics(
    BuildContext context,
    GoalProvider goalProvider,
  ) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.priority_high, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Text(
                'Goals by Priority',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...GoalPriority.values.map((priority) {
            final count = goalProvider.goalsByPriority[priority] ?? 0;
            final color = _getPriorityColor(priority, theme);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${priority.toString().split('.').last.capitalize()} Priority',
                      style: theme.textTheme.bodyLarge,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      count.toString(),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildGoalCompletionOverview(
    BuildContext context,
    GoalProvider goalProvider,
  ) {
    return SizedBox(height: 150,
      child: ListView.builder(itemCount: goalProvider.mainGoalCompletionWithSubgoal.length, itemBuilder: (context, index) {
        return 
          Card(
            color: Color(0xff2b2d30),
            child: ListTile(
              title: Text(goalProvider.mainGoalCompletionWithSubgoal[index]),
           leading: Icon(Icons.incomplete_circle), ),
          );
      }),
    );
  }
}
