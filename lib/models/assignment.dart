class Assignment {
  final String id;
  final String title;
  final String description;
  final String subject;
  final DateTime deadline;
  final String mode; // Online/Offline
  final String? fileUrl;
  final String? fileName;
  final bool isCompleted;
  final String userId;
  final DateTime createdAt;

  Assignment({
    required this.id,
    required this.title,
    required this.description,
    required this.subject,
    required this.deadline,
    required this.mode,
    this.fileUrl,
    this.fileName,
    this.isCompleted = false,
    required this.userId,
    required this.createdAt,
  });

  factory Assignment.fromMap(Map<String, dynamic> map, String id) {
    return Assignment(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      subject: map['subject'] ?? '',
      deadline: DateTime.parse(map['deadline']),
      mode: map['mode'] ?? 'Online',
      fileUrl: map['fileUrl'],
      fileName: map['fileName'],
      isCompleted: map['isCompleted'] ?? false,
      userId: map['userId'] ?? '',
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'subject': subject,
      'deadline': deadline.toIso8601String(),
      'mode': mode,
      'fileUrl': fileUrl,
      'fileName': fileName,
      'isCompleted': isCompleted,
      'userId': userId,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}