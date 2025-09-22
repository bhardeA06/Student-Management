// screens/profile_screen_sqlite.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider_sqlite.dart';
import '../providers/assignment_provider_sqlite.dart';
import 'login_signup_screen_sqlite.dart';

class ProfileScreenSQLite extends StatefulWidget {
  const ProfileScreenSQLite({super.key});

  @override
  _ProfileScreenSQLiteState createState() => _ProfileScreenSQLiteState();
}

class _ProfileScreenSQLiteState extends State<ProfileScreenSQLite> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _academicYearController = TextEditingController();
  final _semesterController = TextEditingController();
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    AuthProviderSQLite authProvider =
    Provider.of<AuthProviderSQLite>(context, listen: false);
    _nameController.text = authProvider.currentUser?.name ?? '';
    _academicYearController.text =
        authProvider.currentUser?.academicYear ?? '';
    _semesterController.text = authProvider.currentUser?.semester ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.save : Icons.edit),
            onPressed: _isEditing ? _saveProfile : _toggleEdit,
          ),
        ],
      ),
      body: Consumer2<AuthProviderSQLite, AssignmentProviderSQLite>(
        builder: (context, authProvider, assignmentProvider, child) {
          return SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                // Profile Header
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue[600]!, Colors.blue[400]!],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.white,
                        child: Icon(
                          Icons.person,
                          size: 60,
                          color: Colors.blue[600],
                        ),
                      ),
                      SizedBox(height: 16),
                      Text(
                        authProvider.currentUser?.name ?? 'Student',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        authProvider.currentUser?.email ?? '',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20),

                // Profile Form
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nameController,
                        enabled: _isEditing,
                        decoration: InputDecoration(
                          labelText: 'Full Name',
                          prefixIcon: Icon(Icons.person),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your name';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _academicYearController,
                              enabled: _isEditing,
                              decoration: InputDecoration(
                                labelText: 'Academic Year',
                                prefixIcon: Icon(Icons.school),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Required';
                                }
                                return null;
                              },
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _semesterController,
                              enabled: _isEditing,
                              decoration: InputDecoration(
                                labelText: 'Semester',
                                prefixIcon: Icon(Icons.book),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Required';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 30),

                // Statistics
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Statistics',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatItem(
                            'Total',
                            assignmentProvider.totalAssignments.toString(),
                            Icons.assignment,
                            Colors.blue,
                          ),
                          _buildStatItem(
                            'Pending',
                            assignmentProvider.pendingAssignments.toString(),
                            Icons.pending,
                            Colors.orange,
                          ),
                          _buildStatItem(
                            'Completed',
                            assignmentProvider.completedAssignments.toString(),
                            Icons.check_circle,
                            Colors.green,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20),

                // Action Buttons
                Column(
                  children: [
                    ElevatedButton(
                      onPressed: _showClearCompletedDialog,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        minimumSize: Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text('Clear Completed Assignments'),
                    ),
                    SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _logout,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        minimumSize: Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text('Logout'),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  void _toggleEdit() {
    setState(() {
      _isEditing = !_isEditing;
    });
  }

  void _saveProfile() async {
  if (_formKey.currentState!.validate()) {
    AuthProviderSQLite authProvider =
        Provider.of<AuthProviderSQLite>(context, listen: false);

    AuthResult result = await authProvider.updateProfile(
      name: _nameController.text.trim(),
      academicYear: _academicYearController.text.trim(),
      semester: _semesterController.text.trim(),
    );

    if (result.success) {
      setState(() {
        _isEditing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message)),
      );
    }
  }
}


  void _showClearCompletedDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Clear Completed Assignments'),
          content: Text(
              'Are you sure you want to delete all completed assignments? This action cannot be undone.'),
          actions: [
            TextButton(
              child: Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: Text('Clear', style: TextStyle(color: Colors.red)),
              onPressed: () async {
                Navigator.of(context).pop();
                AssignmentProviderSQLite assignmentProvider =
                Provider.of<AssignmentProviderSQLite>(context, listen: false);
                bool success = await assignmentProvider.clearCompletedAssignments(
                    Provider.of<AuthProviderSQLite>(context, listen: false).currentUser!.id
                );

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success
                        ? 'Completed assignments cleared'
                        : 'Failed to clear assignments'),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  void _logout() async {
    AuthProviderSQLite authProvider =
    Provider.of<AuthProviderSQLite>(context, listen: false);
    await authProvider.signOut();

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => LoginSignupScreenSQLite()),
          (Route<dynamic> route) => false,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _academicYearController.dispose();
    _semesterController.dispose();
    super.dispose();
  }
}
