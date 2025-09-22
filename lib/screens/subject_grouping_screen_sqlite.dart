// ===========================================
// screens/subject_grouping_screen_sqlite.dart
// ===========================================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/assignment_provider_sqlite.dart';
import '../models/assignment_sqlite.dart';

class SubjectGroupingScreenSQLite extends StatelessWidget {
  const SubjectGroupingScreenSQLite({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Subject Groups'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
      ),
      body: Consumer<AssignmentProviderSQLite>(
        builder: (context, assignmentProvider, child) {
          if (assignmentProvider.isLoading) {
            return Center(child: CircularProgressIndicator());
          }

          Map<String, List<AssignmentSQLite>> groupedAssignments = assignmentProvider.assignmentsBySubject;

          if (groupedAssignments.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.book, size: 64, color: Colors.grey[400]),
                  SizedBox(height: 16),
                  Text(
                    'No assignments found',
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: groupedAssignments.keys.length,
            itemBuilder: (context, index) {
              String subject = groupedAssignments.keys.elementAt(index);
              List<AssignmentSQLite> assignments = groupedAssignments[subject]!;
              int pendingCount = assignments.where((a) => !a.isCompleted).length;
              int completedCount = assignments.where((a) => a.isCompleted).length;

              return _buildSubjectGroup(context, subject, assignments, pendingCount, completedCount);
            },
          );
        },
      ),
    );
  }

  Widget _buildSubjectGroup(BuildContext context, String subject, List<AssignmentSQLite> assignments,
      int pendingCount, int completedCount) {
    return Card(
      margin: EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue[600],
          child: Text(
            subject.substring(0, 1).toUpperCase(),
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          subject,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text(
          '$pendingCount pending • $completedCount completed',
          style: TextStyle(color: Colors.grey[600]),
        ),
        children: assignments.map((assignment) {
          return ListTile(
            contentPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            title: Text(
              assignment.title,
              style: TextStyle(
                decoration: assignment.isCompleted ? TextDecoration.lineThrough : null,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(assignment.description, maxLines: 1, overflow: TextOverflow.ellipsis),
                SizedBox(height: 4),
                Text(
                  'Due: ${DateFormat('MMM dd, yyyy').format(assignment.deadline)}',
                  style: TextStyle(
                    color: assignment.deadline.isBefore(DateTime.now()) && !assignment.isCompleted
                        ? Colors.red : Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            trailing: Icon(
              assignment.isCompleted ? Icons.check_circle : Icons.pending,
              color: assignment.isCompleted ? Colors.green : Colors.orange,
            ),
          );
        }).toList(),
      ),
    );
  }
}