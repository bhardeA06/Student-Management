// screens/assignment_list_screen_sqlite.dart
// ===========================================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/assignment_provider_sqlite.dart';
import '../models/assignment_sqlite.dart';

class AssignmentListScreenSQLite extends StatelessWidget {
  const AssignmentListScreenSQLite({super.key});

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
title: Text('Assignments'),
backgroundColor: Colors.blue[600],
foregroundColor: Colors.white,
),
body: Consumer<AssignmentProviderSQLite>(
builder: (context, assignmentProvider, child) {
if (assignmentProvider.isLoading) {
return Center(child: CircularProgressIndicator());
}

return Column(
children: [
Container(
color: Colors.grey[100],
child: Row(
children: [
Expanded(
child: _buildFilterTab(
'All',
assignmentProvider.selectedFilter == 'All',
() => assignmentProvider.setFilter('All'),
),
),
Expanded(
child: _buildFilterTab(
'Pending',
assignmentProvider.selectedFilter == 'Pending',
() => assignmentProvider.setFilter('Pending'),
),
),
Expanded(
child: _buildFilterTab(
'Completed',
assignmentProvider.selectedFilter == 'Completed',
() => assignmentProvider.setFilter('Completed'),
),
),
],
),
),

Expanded(
child: assignmentProvider.filteredAssignments.isEmpty
? Center(
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
Icon(
Icons.assignment,
size: 64,
color: Colors.grey[400],
),
SizedBox(height: 16),
Text(
'No assignments found',
style: TextStyle(
fontSize: 18,
color: Colors.grey[600],
),
),
],
),
)
    : ListView.builder(
padding: EdgeInsets.all(16),
itemCount: assignmentProvider.filteredAssignments.length,
itemBuilder: (context, index) {
AssignmentSQLite assignment = assignmentProvider.filteredAssignments[index];
return _buildAssignmentCard(context, assignment, assignmentProvider);
},
),
),
],
);
},
),
);
}

Widget _buildFilterTab(String title, bool isSelected, VoidCallback onTap) {
return GestureDetector(
onTap: onTap,
child: Container(
padding: EdgeInsets.symmetric(vertical: 12),
decoration: BoxDecoration(
color: isSelected ? Colors.blue[600] : Colors.transparent,
border: Border(
bottom: BorderSide(
color: isSelected ? Colors.blue[600]! : Colors.transparent,
width: 2,
),
),
),
child: Text(
title,
textAlign: TextAlign.center,
style: TextStyle(
color: isSelected ? Colors.white : Colors.grey[600],
fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
),
),
),
);
}

Widget _buildAssignmentCard(BuildContext context, AssignmentSQLite assignment,
AssignmentProviderSQLite provider) {
bool isOverdue = assignment.deadline.isBefore(DateTime.now()) && !assignment.isCompleted;

return Dismissible(
key: Key(assignment.id),
background: Container(
color: Colors.green,
alignment: Alignment.centerLeft,
padding: EdgeInsets.only(left: 20),
child: Icon(Icons.check, color: Colors.white),
),
secondaryBackground: Container(
color: Colors.red,
alignment: Alignment.centerRight,
padding: EdgeInsets.only(right: 20),
child: Icon(Icons.delete, color: Colors.white),
),
onDismissed: (direction) {
if (direction == DismissDirection.startToEnd) {
provider.updateAssignmentStatus(assignment.id, true);
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text('Assignment marked as completed')),
);
} else {
provider.deleteAssignment(assignment.id);
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text('Assignment deleted')),
);
}
},
child: Card(
margin: EdgeInsets.only(bottom: 12),
elevation: 2,
child: Padding(
padding: EdgeInsets.all(16),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Row(
children: [
Expanded(
child: Text(
assignment.title,
style: TextStyle(
fontSize: 18,
fontWeight: FontWeight.bold,
decoration: assignment.isCompleted ? TextDecoration.lineThrough : null,
),
),
),
Chip(
label: Text(
assignment.subject,
style: TextStyle(fontSize: 12),
),
backgroundColor: Colors.blue[100],
),
],
),
SizedBox(height: 8),
Text(
assignment.description,
style: TextStyle(
color: Colors.grey[600],
fontSize: 14,
),
maxLines: 2,
overflow: TextOverflow.ellipsis,
),
SizedBox(height: 12),
Row(
children: [
Icon(
Icons.schedule,
size: 16,
color: isOverdue ? Colors.red : Colors.grey[600],
),
SizedBox(width: 4),
Text(
DateFormat('MMM dd, yyyy').format(assignment.deadline),
style: TextStyle(
color: isOverdue ? Colors.red : Colors.grey[600],
fontWeight: isOverdue ? FontWeight.bold : FontWeight.normal,
),
),
Spacer(),
Chip(
label: Text(
assignment.mode,
style: TextStyle(fontSize: 10),
),
backgroundColor: assignment.mode == 'Online' ? Colors.green[100] : Colors.orange[100],
),
SizedBox(width: 8),
Icon(
assignment.isCompleted ? Icons.check_circle : Icons.pending,
color: assignment.isCompleted ? Colors.green : Colors.orange,
),
],
),
if (assignment.fileName != null) ...[
SizedBox(height: 8),
Row(
children: [
Icon(Icons.attach_file, size: 16, color: Colors.grey[600]),
SizedBox(width: 4),
Text(
assignment.fileName!,
style: TextStyle(
color: Colors.blue[600],
fontSize: 12,
),
),
],
),
],
],
),
),
),
);
}
}