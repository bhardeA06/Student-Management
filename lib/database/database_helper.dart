// database/database_helper.dart
// ===========================================
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/assignment_sqlite.dart';
import '../models/user_model_sqlite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('student_assignments.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        academic_year TEXT,
        semester TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE assignments(
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        subject TEXT NOT NULL,
        deadline TEXT NOT NULL,
        mode TEXT NOT NULL,
        file_path TEXT,
        file_name TEXT,
        is_completed INTEGER NOT NULL DEFAULT 0,
        user_id TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');
  }

  Future<int> deleteUser(int id) async {
  final db = await database;
  return await db.delete(
    'users',
    where: 'id = ?',
    whereArgs: [id],
  );
}


  // User operations
  Future<String?> createUser(UserModelSQLite user) async {
    try {
      final db = await instance.database;
      await db.insert('users', user.toMap());
      return user.id;
    } catch (e) {
      return null;
    }
  }

  Future<UserModelSQLite?> getUser(String email) async {
    final db = await instance.database;
    final maps = await db.query('users', where: 'email = ?', whereArgs: [email]);

    if (maps.isNotEmpty) {
      return UserModelSQLite.fromMap(maps.first);
    }
    return null;
  }

  Future<UserModelSQLite?> getUserById(String id) async {
    final db = await instance.database;
    final maps = await db.query('users', where: 'id = ?', whereArgs: [id]);

    if (maps.isNotEmpty) {
      return UserModelSQLite.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateUser(UserModelSQLite user) async {
    final db = await instance.database;
    return db.update('users', user.toMap(), where: 'id = ?', whereArgs: [user.id]);
  }

  // Assignment operations
  Future<String> createAssignment(AssignmentSQLite assignment) async {
    final db = await instance.database;
    await db.insert('assignments', assignment.toMap());
    return assignment.id;
  }

  Future<List<AssignmentSQLite>> getAssignments(String userId) async {
    final db = await instance.database;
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

  Future<int> updateAssignment(AssignmentSQLite assignment) async {
    final db = await instance.database;
    return db.update('assignments', assignment.toMap(), where: 'id = ?', whereArgs: [assignment.id]);
  }

  Future<int> deleteAssignment(String id) async {
    final db = await instance.database;
    return await db.delete('assignments', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteCompletedAssignments(String userId) async {
    final db = await instance.database;
    return await db.delete(
      'assignments',
      where: 'user_id = ? AND is_completed = 1',
      whereArgs: [userId],
    );
  }

  Future close() async {
    final db = await instance.database;
    db.close();
    _database = null;
  }
}
