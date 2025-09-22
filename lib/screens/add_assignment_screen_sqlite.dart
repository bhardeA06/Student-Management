//screens/add_assignment_screen_sqlite.dart
// ===========================================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../providers/assignment_provider_sqlite.dart';
import '../providers/auth_provider_sqlite.dart';

class AddAssignmentScreenSQLite extends StatefulWidget {
  const AddAssignmentScreenSQLite({super.key});

@override
_AddAssignmentScreenSQLiteState createState() => _AddAssignmentScreenSQLiteState();
}

class _AddAssignmentScreenSQLiteState extends State<AddAssignmentScreenSQLite> {
final _formKey = GlobalKey<FormState>();
final _titleController = TextEditingController();
final _descriptionController = TextEditingController();

String _selectedSubject = 'Computer Science';
String _selectedMode = 'Online';
DateTime? _selectedDeadline;
PlatformFile? _selectedFile;

final List<String> _subjects = [
'Computer Science',
'Mathematics',
'Physics',
'Chemistry',
'Biology',
'English',
'History',
'Geography',
'Economics',
'Psychology',
];

final List<String> _modes = ['Online', 'Offline'];

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
title: Text('Add Assignment'),
backgroundColor: Colors.blue[600],
foregroundColor: Colors.white,
),
body: Consumer<AssignmentProviderSQLite>(
builder: (context, assignmentProvider, child) {
return SingleChildScrollView(
padding: EdgeInsets.all(16),
child: Form(
key: _formKey,
child: Column(
crossAxisAlignment: CrossAxisAlignment.stretch,
children: [
TextFormField(
controller: _titleController,
decoration: InputDecoration(
labelText: 'Assignment Title',
border: OutlineInputBorder(
borderRadius: BorderRadius.circular(12),
),
prefixIcon: Icon(Icons.title),
),
validator: (value) {
if (value == null || value.isEmpty) {
return 'Please enter a title';
}
return null;
},
),
SizedBox(height: 16),

TextFormField(
controller: _descriptionController,
maxLines: 4,
decoration: InputDecoration(
labelText: 'Description',
border: OutlineInputBorder(
borderRadius: BorderRadius.circular(12),
),
prefixIcon: Icon(Icons.description),
),
validator: (value) {
if (value == null || value.isEmpty) {
return 'Please enter a description';
}
return null;
},
),
SizedBox(height: 16),

DropdownButtonFormField<String>(
value: _selectedSubject,
decoration: InputDecoration(
labelText: 'Subject',
border: OutlineInputBorder(
borderRadius: BorderRadius.circular(12),
),
prefixIcon: Icon(Icons.book),
),
items: _subjects.map((String subject) {
return DropdownMenuItem<String>(
value: subject,
child: Text(subject),
);
}).toList(),
onChanged: (String? newValue) {
setState(() {
_selectedSubject = newValue!;
});
},
),
SizedBox(height: 16),

InkWell(
onTap: () async {
DateTime? picked = await showDatePicker(
context: context,
initialDate: DateTime.now().add(Duration(days: 1)),
firstDate: DateTime.now(),
lastDate: DateTime.now().add(Duration(days: 365)),
);
if (picked != null) {
setState(() {
_selectedDeadline = picked;
});
}
},
child: Container(
padding: EdgeInsets.all(16),
decoration: BoxDecoration(
border: Border.all(color: Colors.grey),
borderRadius: BorderRadius.circular(12),
),
child: Row(
children: [
Icon(Icons.calendar_today, color: Colors.grey[600]),
SizedBox(width: 12),
Text(
_selectedDeadline == null
? 'Select Deadline'
    : '${_selectedDeadline!.day}/${_selectedDeadline!.month}/${_selectedDeadline!.year}',
style: TextStyle(
fontSize: 16,
color: _selectedDeadline == null ? Colors.grey[600] : Colors.black,
),
),
],
),
),
),
SizedBox(height: 16),

DropdownButtonFormField<String>(
value: _selectedMode,
decoration: InputDecoration(
labelText: 'Mode',
border: OutlineInputBorder(
borderRadius: BorderRadius.circular(12),
),
prefixIcon: Icon(Icons.computer),
),
items: _modes.map((String mode) {
return DropdownMenuItem<String>(
value: mode,
child: Text(mode),
);
}).toList(),
onChanged: (String? newValue) {
setState(() {
_selectedMode = newValue!;
});
},
),
SizedBox(height: 16),

InkWell(
onTap: _pickFile,
child: Container(
padding: EdgeInsets.all(16),
decoration: BoxDecoration(
border: Border.all(color: Colors.grey),
borderRadius: BorderRadius.circular(12),
),
child: Row(
children: [
Icon(Icons.attach_file, color: Colors.grey[600]),
SizedBox(width: 12),
Expanded(
child: Text(
_selectedFile == null
? 'Attach File (Optional)'
    : _selectedFile!.name,
style: TextStyle(
fontSize: 16,
color: _selectedFile == null ? Colors.grey[600] : Colors.black,
),
),
),
if (_selectedFile != null)
IconButton(
icon: Icon(Icons.close),
onPressed: () {
setState(() {
_selectedFile = null;
});
},
),
],
),
),
),
SizedBox(height: 32),

ElevatedButton(
onPressed: assignmentProvider.isLoading ? null : _saveAssignment,
style: ElevatedButton.styleFrom(
backgroundColor: Colors.blue[600],
foregroundColor: Colors.white,
padding: EdgeInsets.symmetric(vertical: 16),
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(12),
),
),
child: assignmentProvider.isLoading
? CircularProgressIndicator(color: Colors.white)
    : Text(
'Save Assignment',
style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
),
),
],
),
),
);
},
),
);
}

void _pickFile() async {
FilePickerResult? result = await FilePicker.platform.pickFiles(
type: FileType.custom,
allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png'],
);

if (result != null) {
setState(() {
_selectedFile = result.files.first;
});
}
}

void _saveAssignment() async {
if (_formKey.currentState!.validate()) {
if (_selectedDeadline == null) {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text('Please select a deadline')),
);
return;
}

final authProvider = Provider.of<AuthProviderSQLite>(context, listen: false);
final assignmentProvider = Provider.of<AssignmentProviderSQLite>(context, listen: false);

if (authProvider.currentUser != null) {
bool success = await assignmentProvider.addAssignment(
userId: authProvider.currentUser!.id,
title: _titleController.text.trim(),
description: _descriptionController.text.trim(),
subject: _selectedSubject,
deadline: _selectedDeadline!,
mode: _selectedMode,
file: _selectedFile,
);

if (success) {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text('Assignment added successfully')),
);
Navigator.of(context).pop();
} else {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text('Failed to add assignment')),
);
}
}
}
}

@override
void dispose() {
_titleController.dispose();
_descriptionController.dispose();
super.dispose();
}
}
