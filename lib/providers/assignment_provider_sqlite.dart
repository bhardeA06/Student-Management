// providers/assignment_provider_sqlite.dart
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../database/database_helper.dart';
import '../models/assignment_sqlite.dart';

class AssignmentProviderSQLite extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  List<AssignmentSQLite> _assignments = [];
  bool _isLoading = false;
  String _selectedFilter = 'All';

  List<AssignmentSQLite> get assignments => _assignments;
  bool get isLoading => _isLoading;
  String get selectedFilter => _selectedFilter;

  List<AssignmentSQLite> get filteredAssignments {
    switch (_selectedFilter) {
      case 'Pending':
        return _assignments.where((a) => !a.isCompleted).toList();
      case 'Completed':
        return _assignments.where((a) => a.isCompleted).toList();
      default:
        return _assignments;
    }
  }

  Map<String, List<AssignmentSQLite>> get assignmentsBySubject {
    Map<String, List<AssignmentSQLite>> grouped = {};
    for (AssignmentSQLite assignment in _assignments) {
      if (!grouped.containsKey(assignment.subject)) {
        grouped[assignment.subject] = [];
      }
      grouped[assignment.subject]!.add(assignment);
    }
    return grouped;
  }

  List<AssignmentSQLite> get upcomingAssignments {
    DateTime now = DateTime.now();
    return _assignments
        .where((a) => !a.isCompleted && a.deadline.isAfter(now))
        .toList()
      ..sort((a, b) => a.deadline.compareTo(b.deadline));
  }

  void setFilter(String filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  Future<void> loadAssignments(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _assignments = await _getAssignments(userId);
    } catch (e) {
      print('Error loading assignments: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addAssignment({
    required String userId,
    required String title,
    required String description,
    required String subject,
    required DateTime deadline,
    required String mode,
    PlatformFile? file,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      String? filePath;
      String? fileName;

      // Save file locally if provided
      if (file != null) {
        fileName = file.name;
        Directory appDir = await getApplicationDocumentsDirectory();
        String assignmentDir = '${appDir.path}/assignments/$userId';
        await Directory(assignmentDir).create(recursive: true);

        filePath = '$assignmentDir/$fileName';

        if (file.path != null) {
          File sourceFile = File(file.path!);
          await sourceFile.copy(filePath);
        }
      }

      AssignmentSQLite assignment = AssignmentSQLite(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        description: description,
        subject: subject,
        deadline: deadline,
        mode: mode,
        filePath: filePath,
        fileName: fileName,
        userId: userId,
        createdAt: DateTime.now(),
      );

      await _createAssignment(assignment);
      await loadAssignments(userId);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      print('Error adding assignment: $e');
      return false;
    }
  }

  Future<bool> updateAssignmentStatus(String assignmentId, bool isCompleted) async {
    try {
      int index = _assignments.indexWhere((a) => a.id == assignmentId);
      if (index != -1) {
        AssignmentSQLite updatedAssignment = AssignmentSQLite(
          id: _assignments[index].id,
          title: _assignments[index].title,
          description: _assignments[index].description,
          subject: _assignments[index].subject,
          deadline: _assignments[index].deadline,
          mode: _assignments[index].mode,
          filePath: _assignments[index].filePath,
          fileName: _assignments[index].fileName,
          isCompleted: isCompleted,
          userId: _assignments[index].userId,
          createdAt: _assignments[index].createdAt,
        );

        await _updateAssignment(updatedAssignment);
        _assignments[index] = updatedAssignment;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print('Error updating assignment status: $e');
      return false;
    }
  }

  Future<bool> deleteAssignment(String assignmentId) async {
    try {
      // Find assignment to delete associated file
      AssignmentSQLite? assignment = _assignments.firstWhere((a) => a.id == assignmentId);

      // Delete associated file if exists
      if (assignment.filePath != null) {
        File file = File(assignment.filePath!);
        if (await file.exists()) {
          await file.delete();
        }
      }

      await _deleteAssignment(assignmentId);
      _assignments.removeWhere((a) => a.id == assignmentId);
      notifyListeners();
      return true;
    } catch (e) {
      print('Error deleting assignment: $e');
      return false;
    }
  }

  Future<bool> clearCompletedAssignments(String userId) async {
    try {
      // Delete files for completed assignments
      List<AssignmentSQLite> completedAssignments = _assignments.where((a) => a.isCompleted).toList();

      for (AssignmentSQLite assignment in completedAssignments) {
        if (assignment.filePath != null) {
          File file = File(assignment.filePath!);
          if (await file.exists()) {
            await file.delete();
          }
        }
      }

      await _deleteCompletedAssignments(userId);
      _assignments.removeWhere((a) => a.isCompleted);
      notifyListeners();
      return true;
    } catch (e) {
      print('Error clearing completed assignments: $e');
      return false;
    }
  }

  // Getters for statistics
  int get totalAssignments => _assignments.length;
  int get pendingAssignments => _assignments.where((a) => !a.isCompleted).length;
  int get completedAssignments => _assignments.where((a) => a.isCompleted).length;

  List<AssignmentSQLite> getAssignmentsForDate(DateTime date) {
    return _assignments.where((assignment) {
      return assignment.deadline.year == date.year &&
          assignment.deadline.month == date.month &&
          assignment.deadline.day == date.day;
    }).toList();
  }

  // Database operations
  Future<String> _createAssignment(AssignmentSQLite assignment) async {
    final db = await _db.database;
    await db.insert('assignments', assignment.toMap());
    return assignment.id;
  }

  Future<List<AssignmentSQLite>> _getAssignments(String userId) async {
    final db = await _db.database;

    final maps = await db.query(
      'assignments',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'deadline ASC',
    );

    return List.generate(maps.length, (i) {
      return AssignmentSQLite.fromMap(maps[i]);
    });
  }

  Future<int> _updateAssignment(AssignmentSQLite assignment) async {
    final db = await _db.database;

    return db.update(
      'assignments',
      assignment.toMap(),
      where: 'id = ?',
      whereArgs: [assignment.id],
    );
  }

  Future<int> _deleteAssignment(String id) async {
    final db = await _db.database;

    return await db.delete(
      'assignments',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> _deleteCompletedAssignments(String userId) async {
    final db = await _db.database;

    return await db.delete(
      'assignments',
      where: 'user_id = ? AND is_completed = 1',
      whereArgs: [userId],
    );
  }

  // Get assignments by subject for repository screen
  Map<String, List<AssignmentSQLite>> getAssignmentsWithFiles() {
    List<AssignmentSQLite> assignmentsWithFiles = _assignments
        .where((assignment) => assignment.filePath != null)
        .toList();

    Map<String, List<AssignmentSQLite>> filesBySubject = {};
    for (AssignmentSQLite assignment in assignmentsWithFiles) {
      if (!filesBySubject.containsKey(assignment.subject)) {
        filesBySubject[assignment.subject] = [];
      }
      filesBySubject[assignment.subject]!.add(assignment);
    }
    return filesBySubject;
  }

  // Get assignments due in next 7 days for notifications
  List<AssignmentSQLite> getUpcomingDeadlines({int days = 7}) {
    DateTime now = DateTime.now();
    DateTime futureDate = now.add(Duration(days: days));

    return _assignments
        .where((a) => !a.isCompleted &&
        a.deadline.isAfter(now) &&
        a.deadline.isBefore(futureDate))
        .toList()
      ..sort((a, b) => a.deadline.compareTo(b.deadline));
  }

  // Search assignments
  List<AssignmentSQLite> searchAssignments(String query) {
    if (query.isEmpty) return _assignments;

    String lowercaseQuery = query.toLowerCase();
    return _assignments.where((assignment) {
      return assignment.title.toLowerCase().contains(lowercaseQuery) ||
          assignment.description.toLowerCase().contains(lowercaseQuery) ||
          assignment.subject.toLowerCase().contains(lowercaseQuery);
    }).toList();
  }

  // Get assignments by completion status
  List<AssignmentSQLite> getAssignmentsByStatus({required bool isCompleted}) {
    return _assignments.where((a) => a.isCompleted == isCompleted).toList();
  }

  // Get overdue assignments
  List<AssignmentSQLite> get overdueAssignments {
    DateTime now = DateTime.now();
    return _assignments
        .where((a) => !a.isCompleted && a.deadline.isBefore(now))
        .toList()
      ..sort((a, b) => b.deadline.compareTo(a.deadline)); // Most recent first
  }

  // Update assignment (for editing)
  Future<bool> updateAssignment(AssignmentSQLite updatedAssignment) async {
    try {
      await _updateAssignment(updatedAssignment);

      int index = _assignments.indexWhere((a) => a.id == updatedAssignment.id);
      if (index != -1) {
        _assignments[index] = updatedAssignment;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print('Error updating assignment: $e');
      return false;
    }
  }
}