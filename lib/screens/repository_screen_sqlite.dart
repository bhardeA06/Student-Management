// screens/repository_screen_sqlite.dart
// ===========================================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io';
import '../providers/assignment_provider_sqlite.dart';
import '../models/assignment_sqlite.dart';

class RepositoryScreenSQLite extends StatelessWidget {
  const RepositoryScreenSQLite({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Repository'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
      ),
      body: Consumer<AssignmentProviderSQLite>(
        builder: (context, assignmentProvider, child) {
          List<AssignmentSQLite> assignmentsWithFiles = assignmentProvider.assignments
              .where((assignment) => assignment.filePath != null)
              .toList();

          if (assignmentsWithFiles.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.folder_open, size: 64, color: Colors.grey[400]),
                  SizedBox(height: 16),
                  Text(
                    'No files uploaded yet',
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          Map<String, List<AssignmentSQLite>> filesBySubject = {};
          for (AssignmentSQLite assignment in assignmentsWithFiles) {
            if (!filesBySubject.containsKey(assignment.subject)) {
              filesBySubject[assignment.subject] = [];
            }
            filesBySubject[assignment.subject]!.add(assignment);
          }

          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: filesBySubject.keys.length,
            itemBuilder: (context, index) {
              String subject = filesBySubject.keys.elementAt(index);
              List<AssignmentSQLite> assignments = filesBySubject[subject]!;

              return Card(
                margin: EdgeInsets.only(bottom: 16),
                child: ExpansionTile(
                  leading: Icon(Icons.folder, color: Colors.blue[600]),
                  title: Text(
                    subject,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('${assignments.length} file${assignments.length > 1 ? 's' : ''}'),
                  children: assignments.map((assignment) {
                    return ListTile(
                      leading: Icon(_getFileIcon(assignment.fileName!)),
                      title: Text(assignment.fileName!),
                      subtitle: Text(assignment.title),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(Icons.open_in_new, color: Colors.blue[600]),
                            onPressed: () => _openFile(assignment.filePath!),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              );
            },
          );
        },
      ),
    );
  }

  IconData _getFileIcon(String fileName) {
    String extension = fileName.toLowerCase().split('.').last;
    switch (extension) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Icons.image;
      default:
        return Icons.insert_drive_file;
    }
  }

  void _openFile(String filePath) async {
    try {
      File file = File(filePath);
      if (await file.exists()) {
        // For mobile platforms, you might need to use a file viewer
        // This is a simplified version - you may need additional packages
        print('Opening file: $filePath');
        // You can implement file opening logic here
      } else {
        print('File not found: $filePath');
      }
    } catch (e) {
      print('Error opening file: $e');
    }
  }
}