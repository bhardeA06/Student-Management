import 'dart:convert';
import 'package:crypto/crypto.dart';

class UserModelSQLite {
  final String id;
  final String name;
  final String email;
  final String password;
  final String academicYear;
  final String semester;
  final DateTime createdAt;

  UserModelSQLite({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.academicYear,
    required this.semester,
    required this.createdAt,
  });

  static String hashPassword(String password) {
    var bytes = utf8.encode(password);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  bool verifyPassword(String password) {
    return this.password == hashPassword(password);
  }

  factory UserModelSQLite.fromMap(Map<String, dynamic> map) {
    return UserModelSQLite(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      password: map['password'],
      academicYear: map['academic_year'] ?? '',
      semester: map['semester'] ?? '',
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'academic_year': academicYear,
      'semester': semester,
      'created_at': createdAt.toIso8601String(),
    };
  }
}