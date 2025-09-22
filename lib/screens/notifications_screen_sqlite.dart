import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/assignment_provider_sqlite.dart';
import '../models/assignment_sqlite.dart';

class NotificationsScreenSQLite extends StatelessWidget {
  const NotificationsScreenSQLite({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Reminders'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
      ),
      body: Consumer<AssignmentProviderSQLite>(
        builder: (context, assignmentProvider, child) {
          List<AssignmentSQLite> upcomingAssignments = assignmentProvider.upcomingAssignments;

          if (upcomingAssignments.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_off, size: 64, color: Colors.grey[400]),
                  SizedBox(height: 16),
                  Text(
                    'No upcoming deadlines',
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: upcomingAssignments.length,
            itemBuilder: (context, index) {
              AssignmentSQLite assignment = upcomingAssignments[index];
              return _buildReminderCard(assignment);
            },
          );
        },
      ),
    );
  }

  Widget _buildReminderCard(AssignmentSQLite assignment) {
    DateTime now = DateTime.now();
    Duration difference = assignment.deadline.difference(now);

    String timeLeft;
    Color urgencyColor;

    if (difference.inDays > 0) {
      timeLeft = '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} left';
      urgencyColor = difference.inDays <= 2 ? Colors.red : difference.inDays <= 5 ? Colors.orange : Colors.green;
    } else if (difference.inHours > 0) {
      timeLeft = '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} left';
      urgencyColor = Colors.red;
    } else {
      timeLeft = 'Overdue';
      urgencyColor = Colors.red[800]!;
    }

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.notification_important,
                  color: urgencyColor,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    assignment.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Chip(
                  label: Text(
                    timeLeft,
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  backgroundColor: urgencyColor,
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              assignment.subject,
              style: TextStyle(
                color: Colors.blue[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 4),
            Text(
              assignment.description,
              style: TextStyle(color: Colors.grey[600]),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.schedule, size: 16, color: Colors.grey[600]),
                SizedBox(width: 4),
                Text(
                  'Due: ${DateFormat('MMM dd, yyyy').format(assignment.deadline)}',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}