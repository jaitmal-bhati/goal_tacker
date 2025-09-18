import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../model/revision.dart';
import '../../provider/revision_provider.dart';
class RevisionView extends StatefulWidget {
  const RevisionView({super.key});
  @override
  State<RevisionView> createState() => _RevisionViewState();
}

class _RevisionViewState extends State<RevisionView> {
     RevisionStatus _selectedStatus = RevisionStatus.dueToday;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<RevisionProvider>(
        builder: (context, revisionProvider, child) {

          final filteredRevisions = revisionProvider.filterByStatus(_selectedStatus);
          filteredRevisions.sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));

          return Column(
            children: [
              _buildFilterChips(revisionProvider),
              Expanded(
                child: _buildRevisionList(filteredRevisions,revisionProvider),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilterChips(RevisionProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: SingleChildScrollView(scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: RevisionStatus.values.map((status) {
            return FilterChip(showCheckmark: false,
              label: Text(_getStatusText(status),style: TextStyle(color: Theme.of(context).textTheme.titleLarge?.color), ),
              selected: _selectedStatus == status,
              onSelected: (selected) {
                setState(() {
                  _selectedStatus = status;
                });
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  String _getStatusText(RevisionStatus status) {
    switch (status) {
      case RevisionStatus.overdue:
        return 'Overdue';
      case RevisionStatus.dueToday:
        return 'Today';
      case RevisionStatus.upcoming:
        return 'Upcoming';
      case RevisionStatus.completed:
        return 'Completed';
      default:
        return 'All';
    }
  }

  Widget _buildRevisionList(List<Revision> filteredRevisions,RevisionProvider provider) {
    if (filteredRevisions.isEmpty) {
      return const Center(
        child: Text('No revisions scheduled.'),
      );
    }

    return ListView.builder(
      itemCount: filteredRevisions.length,
      itemBuilder: (context, index) {
        final revision = filteredRevisions[index];
        return RevisionCard(
          revision: revision,
          onToggleCompletion: () {
            provider.toggleCompletion(revision.id);
          },
          onDelete: () {
            provider.deleteRevision(revision.id);
          },

        );
      },
    );
  }
}

class RevisionCard extends StatelessWidget {
  final Revision revision;
  final VoidCallback onToggleCompletion;
  final VoidCallback onDelete;


  const RevisionCard({
    super.key,
    required this.revision,
    required this.onToggleCompletion,
    required this.onDelete,

  });

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat("EEE,d-MM-yy").add_jm().format(revision.scheduledDate);
    final isCompleted = revision.isCompleted;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: ListTile(
        leading: Checkbox(
          value: isCompleted,
          onChanged: (bool? value) => onToggleCompletion(),
        ),
        title: Text(
          revision.title,
          style: TextStyle(
            decoration: isCompleted ? TextDecoration.lineThrough : null,
            color: isCompleted ? Colors.grey : null,
          ),
        ),
        subtitle: Text(
          formattedDate,
          style: TextStyle(fontSize: 10,
            color: isCompleted ? Colors.grey : null,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              // onPressed: isCompleted ?  onDelete:null,
               onPressed:   onDelete,
            ),
          ],
        ),
      ),
    );
  }
}