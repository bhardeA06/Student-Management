// models/assignment_sqlite.dart
// ===========================================
class AssignmentSQLite {
  final String id;
  final String title;
  final String description;
  final String subject;
  final DateTime deadline;
  final String mode;
  final String? filePath;
  final String? fileName;
  final bool isCompleted;
  final String userId;
  final DateTime createdAt;

  AssignmentSQLite({
    required this.id,
    required this.title,
    required this.description,
    required this.subject,
    required this.deadline,
    required this.mode,
    this.filePath,
    this.fileName,
    this.isCompleted = false,
    required this.userId,
    required this.createdAt,
  });

  factory AssignmentSQLite.fromMap(Map<String, dynamic> map) {
    return AssignmentSQLite(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      subject: map['subject'],
      deadline: DateTime.parse(map['deadline']),
      mode: map['mode'] ?? 'Online',
      filePath: map['file_path'],
      fileName: map['file_name'],
      isCompleted: map['is_completed'] == 1,
      userId: map['user_id'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'subject': subject,
      'deadline': deadline.toIso8601String(),
      'mode': mode,
      'file_path': filePath,
      'file_name': fileName,
      'is_completed': isCompleted ? 1 : 0,
      'user_id': userId,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
