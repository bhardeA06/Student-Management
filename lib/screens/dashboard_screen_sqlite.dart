import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider_sqlite.dart';
import '../providers/assignment_provider_sqlite.dart';
import 'add_assignment_screen_sqlite.dart';
import 'assignment_list_screen_sqlite.dart';
import 'subject_grouping_screen_sqlite.dart';
import 'calendar_screen_sqlite.dart';
import 'repository_screen_sqlite.dart';
import 'notifications_screen_sqlite.dart';
import 'profile_screen_sqlite.dart';

class DashboardScreenSQLite extends StatefulWidget {
  const DashboardScreenSQLite({super.key});

  @override
  _DashboardScreenSQLiteState createState() => _DashboardScreenSQLiteState();
}

class _DashboardScreenSQLiteState extends State<DashboardScreenSQLite> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProviderSQLite>(context, listen: false);
      final assignmentProvider = Provider.of<AssignmentProviderSQLite>(context, listen: false);

      if (authProvider.currentUser != null) {
        assignmentProvider.loadAssignments(authProvider.currentUser!.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text('Dashboard'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ProfileScreenSQLite()),
              );
            },
          ),
        ],
      ),
      body: Consumer2<AuthProviderSQLite, AssignmentProviderSQLite>(
        builder: (context, authProvider, assignmentProvider, child) {
          if (assignmentProvider.isLoading) {
            return Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome Section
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome back,',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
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
                        '${authProvider.currentUser?.academicYear ?? ''} - ${authProvider.currentUser?.semester ?? ''}',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20),

                // Statistics Cards
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Total',
                        assignmentProvider.totalAssignments.toString(),
                        Icons.assignment,
                        Colors.blue,
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        'Pending',
                        assignmentProvider.pendingAssignments.toString(),
                        Icons.pending,
                        Colors.orange,
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        'Completed',
                        assignmentProvider.completedAssignments.toString(),
                        Icons.check_circle,
                        Colors.green,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 20),

                // Navigation Buttons
                Text(
                  'Quick Actions',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                SizedBox(height: 12),

                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  children: [
                    _buildActionCard(
                      'Add Assignment',
                      Icons.add,
                      Colors.green,
                          () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => AddAssignmentScreenSQLite()),
                      ),
                    ),
                    _buildActionCard(
                      'View Assignments',
                      Icons.list,
                      Colors.blue,
                          () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => AssignmentListScreenSQLite()),
                      ),
                    ),
                    _buildActionCard(
                      'Subjects',
                      Icons.book,
                      Colors.purple,
                          () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => SubjectGroupingScreenSQLite()),
                      ),
                    ),
                    _buildActionCard(
                      'Calendar',
                      Icons.calendar_today,
                      Colors.red,
                          () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => CalendarScreenSQLite()),
                      ),
                    ),
                    _buildActionCard(
                      'Repository',
                      Icons.folder,
                      Colors.brown,
                          () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => RepositoryScreenSQLite()),
                      ),
                    ),
                    _buildActionCard(
                      'Reminders',
                      Icons.notifications,
                      Colors.orange,
                          () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => NotificationsScreenSQLite()),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 20),

                // Upcoming Assignments
                if (assignmentProvider.upcomingAssignments.isNotEmpty) ...[
                  Text(
                    'Upcoming Deadlines',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  SizedBox(height: 12),
                  SizedBox(
                    height: 200,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: assignmentProvider.upcomingAssignments.take(5).length,
                      itemBuilder: (context, index) {
                        final assignment = assignmentProvider.upcomingAssignments[index];
                        return Container(
                          width: 280,
                          margin: EdgeInsets.only(right: 12),
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey[200]!),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                assignment.title,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: 8),
                              Text(
                                assignment.subject,
                                style: TextStyle(
                                  color: Colors.blue[600],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                assignment.description,
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Spacer(),
                              Row(
                                children: [
                                  Icon(Icons.schedule, size: 16, color: Colors.red),
                                  SizedBox(width: 4),
                                  Text(
                                    '${assignment.deadline.day}/${assignment.deadline.month}/${assignment.deadline.year}',
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 40),
            SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}