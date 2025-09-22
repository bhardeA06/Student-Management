class UserModel {
  final String id;
  final String name;
  final String email;
  final String academicYear;
  final String semester;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.academicYear,
    required this.semester,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      academicYear: map['academicYear'] ?? '',
      semester: map['semester'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'academicYear': academicYear,
      'semester': semester,
    };
  }
}