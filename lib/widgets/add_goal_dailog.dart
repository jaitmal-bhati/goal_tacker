import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../main.dart';
import '../model/Goal.dart';
import '../model/SubGoal.dart';
import '../provider/goal_provider.dart';

class AddGoalDialog extends StatefulWidget {
  final String? parentGoalId;
  final String? parentSubGoalId;

  const AddGoalDialog({super.key, this.parentGoalId, this.parentSubGoalId});

  @override
  State<AddGoalDialog> createState() => _AddGoalDialogState();
}

class _AddGoalDialogState extends State<AddGoalDialog>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _marksController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime? _selectedTargetDate;
  GoalPriority _selectedPriority = GoalPriority.medium;
  final Uuid _uuid = const Uuid();

  late AnimationController _slideController;
  late AnimationController _fadeController;

  bool get _isAddingSubGoal => widget.parentGoalId != null;

  bool get _isAddingNestedSubGoal => widget.parentSubGoalId != null;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _slideController.forward();
    _fadeController.forward();
  }

  @override
  void dispose() {
    _slideController.dispose();
    _fadeController.dispose();
    _titleController.dispose();
    _marksController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate:
          _selectedTargetDate ?? DateTime.now().add(Duration(days: 10)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
      builder: (context, child) {
        final theme = Theme.of(context);
        return Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(
              primary: theme.colorScheme.primary,
              onPrimary: theme.colorScheme.onPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedTargetDate) {
      setState(() {
        _selectedTargetDate = picked;
      });
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final goalProvider = Provider.of<GoalProvider>(context, listen: false);

      if (_isAddingSubGoal) {
        final newSubGoal = SubGoal(
          marks: _marksController.text,
          id: _uuid.v4(),
          title: _titleController.text.capitalize(),
          description: _descriptionController.text.capitalize(),
          createdAt: DateTime.now(),
        );
        goalProvider.addSubGoal(
          widget.parentGoalId!,
          newSubGoal,
          widget.parentSubGoalId,
        );
      } else {
        final newGoal = Goal(
          marks: _marksController.text,
          id: _uuid.v4(),
          title: _titleController.text.capitalize(),
          description: _descriptionController.text.capitalize(),
          createdAt: DateTime.now(),
          targetDate: _selectedTargetDate,
          priority: _selectedPriority,
        );
        goalProvider.addGoal(newGoal);
      }
      Navigator.of(context).pop();
    }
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 8,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.4,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // Header with icon and title
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _isAddingSubGoal ? Icons.storage : Icons.topic,
                          color: theme.colorScheme.primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          _isAddingNestedSubGoal
                              ? 'Add Nested Sub-Goal'
                              : _isAddingSubGoal
                              ? 'Add Sub-Goal'
                              : 'Add New Goal',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Title Field
                  TextFormField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      labelText:
                          _isAddingSubGoal ? 'Sub-Goal Title' : 'Goal Title',
                      prefixIcon: Icon(
                        Icons.title,
                        color: theme.colorScheme.primary,
                      ),
                      filled: true,
                      fillColor: theme.colorScheme.primary.withOpacity(0.05),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a title';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  //Marks Field
                  TextFormField(keyboardType: TextInputType.phone,
                    controller: _marksController,
                    decoration: InputDecoration(
                      hintText: 'eg 5 ,10 ,12',
                      floatingLabelBehavior: FloatingLabelBehavior.always,
                      labelText:
                          _isAddingSubGoal ? 'Sub-Goal Marks' : 'Goal Marks',
                      prefixIcon: Icon(
                        Icons.onetwothree,
                        color: theme.colorScheme.primary,
                      ),
                      filled: true,
                      fillColor: theme.colorScheme.primary.withOpacity(0.05),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please Enter Marks eg.(5,8,12)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Description Field
                  TextFormField(keyboardType: TextInputType.multiline,
                    controller: _descriptionController,
                    decoration: InputDecoration(
                      labelText:
                          _isAddingSubGoal
                              ? 'Sub-Goal Description'
                              : 'Goal Description',
                      prefixIcon: Icon(
                        Icons.description,
                        color: theme.colorScheme.primary,
                      ),
                      filled: true,
                      fillColor: theme.colorScheme.primary.withOpacity(0.05),
                    ),
                  ),

                  // Conditional fields for main goals only
                  if (!_isAddingSubGoal) ...[
                    const SizedBox(height: 16),

                    // Target Date Selector
                    InkWell(
                      onTap: () => _selectDate(context),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: theme.colorScheme.outline.withOpacity(0.5),
                          ),
                          borderRadius: BorderRadius.circular(8),
                          color: theme.colorScheme.primary.withOpacity(0.05),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _selectedTargetDate == null
                                    ? 'Select Target Date'
                                    : 'Target Date: ${_selectedTargetDate!.toLocal().toShortDateString()}',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color:
                                      _selectedTargetDate == null
                                          ? theme.colorScheme.onSurface
                                              .withOpacity(0.6)
                                          : theme.colorScheme.onSurface,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: theme.colorScheme.onSurface.withOpacity(
                                0.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Priority Selector
                    Text(
                      'Priority',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children:
                          GoalPriority.values.map((priority) {
                            final isSelected = _selectedPriority == priority;
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  child: InkWell(
                                    onTap: () {
                                      setState(() {
                                        _selectedPriority = priority;
                                      });
                                    },
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                        horizontal: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            isSelected
                                                ? _getPriorityColor(
                                                  priority,
                                                  theme,
                                                )
                                                : theme.colorScheme.surface,
                                        border: Border.all(
                                          color: _getPriorityColor(
                                            priority,
                                            theme,
                                          ),
                                          width: isSelected ? 2 : 1,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        priority
                                            .toString()
                                            .split('.')
                                            .last
                                            .capitalize(),
                                        textAlign: TextAlign.center,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color:
                                                  isSelected
                                                      ? theme
                                                          .colorScheme
                                                          .onPrimary
                                                      : _getPriorityColor(
                                                        priority,
                                                        theme,
                                                      ),
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                    ),
                  ],

                  const SizedBox(height: 32),

                  // Actions
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            color: theme.colorScheme.onSurface.withOpacity(0.7),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton(
                        onPressed: _submitForm,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          _isAddingSubGoal ? 'Add Sub-Goal' : 'Add Goal',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
