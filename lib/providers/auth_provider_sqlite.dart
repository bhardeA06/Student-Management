// providers/auth_provider_sqlite.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/database_helper.dart';
import '../models/user_model_sqlite.dart';

class AuthProviderSQLite extends ChangeNotifier {
  // Private variables
  UserModelSQLite? _currentUser;
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _lastError;
  final DatabaseHelper _db = DatabaseHelper.instance;

  // Getters
  UserModelSQLite? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isSignedIn => _currentUser != null;
  bool get isInitialized => _isInitialized;
  String? get lastError => _lastError;

  // Additional getters for UI convenience
  String get userName => _currentUser?.name ?? 'Student';
  String get userEmail => _currentUser?.email ?? '';
  String get userAcademicYear => _currentUser?.academicYear ?? 'Not Set';
  String get userSemester => _currentUser?.semester ?? 'Not Set';
  DateTime? get userCreatedAt => _currentUser?.createdAt;
  String get userId => _currentUser?.id ?? '';

  // Constructor
  AuthProviderSQLite() {
    _initialize();
  }

  // ========================================
  // INITIALIZATION
  // ========================================

  Future<void> _initialize() async {
    try {
      _isLoading = true;
      notifyListeners();

      await _loadCurrentUser();

      _isInitialized = true;
      _lastError = null;
    } catch (e) {
      _lastError = 'Failed to initialize authentication: $e';
      debugPrint('Auth initialization error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadCurrentUser() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? userId = prefs.getString('current_user_id');
      String? rememberMe = prefs.getString('remember_me');

      if (userId != null && rememberMe == 'true') {
        _currentUser = await _db.getUserById(userId);

        if (_currentUser == null) {
          await _clearUserSession();
        } else {
          await _updateLastLoginTime();
        }
      }
    } catch (e) {
      debugPrint('Error loading current user: $e');
      await _clearUserSession();
    }
  }

  // ========================================
  // AUTHENTICATION METHODS
  // ========================================

  Future<AuthResult> signUp({
    required String email,
    required String password,
    required String name,
    required String academicYear,
    required String semester,
    bool rememberMe = true,
  }) async {
    try {
      _setLoading(true);
      _lastError = null;

      final validationResult =
      _validateSignUpInput(email, password, name, academicYear, semester);
      if (!validationResult.success) return validationResult;

      UserModelSQLite? existingUser =
      await _db.getUser(email.trim().toLowerCase());
      if (existingUser != null) {
        return AuthResult(
          success: false,
          message: 'An account with this email already exists',
        );
      }

      UserModelSQLite newUser = UserModelSQLite(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name.trim(),
        email: email.trim().toLowerCase(),
        password: UserModelSQLite.hashPassword(password),
        academicYear: academicYear.trim(),
        semester: semester.trim(),
        createdAt: DateTime.now(),
      );

      String? userId = await _db.createUser(newUser);
      if (userId != null) {
        _currentUser = newUser;
        await _saveUserSession(userId, rememberMe);

        return AuthResult(
          success: true,
          message: 'Account created successfully! Welcome, ${newUser.name}!',
          user: newUser,
        );
      } else {
        return AuthResult(
          success: false,
          message: 'Failed to create account. Please try again.',
        );
      }
    } catch (e) {
      _lastError = 'Sign up failed: $e';
      return AuthResult(
        success: false,
        message: 'An unexpected error occurred. Please try again.',
      );
    } finally {
      _setLoading(false);
    }
  }

  Future<AuthResult> signIn({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    try {
      _setLoading(true);
      _lastError = null;

      if (email.trim().isEmpty) {
        return AuthResult(success: false, message: 'Please enter your email');
      }
      if (password.isEmpty) {
        return AuthResult(success: false, message: 'Please enter your password');
      }

      UserModelSQLite? user = await _db.getUser(email.trim().toLowerCase());

      if (user == null) {
        return AuthResult(
          success: false,
          message: 'No account found with this email address',
        );
      }

      if (!user.verifyPassword(password)) {
        return AuthResult(
          success: false,
          message: 'Incorrect password. Please try again.',
        );
      }

      _currentUser = user;
      await _saveUserSession(user.id, rememberMe);

      return AuthResult(
        success: true,
        message: 'Welcome back, ${user.name}!',
        user: user,
      );
    } catch (e) {
      _lastError = 'Sign in failed: $e';
      return AuthResult(
        success: false,
        message: 'An unexpected error occurred. Please try again.',
      );
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    try {
      _setLoading(true);
      await _clearUserSession();
      _currentUser = null;
      _lastError = null;
    } catch (e) {
      debugPrint('Error during sign out: $e');
    } finally {
      _setLoading(false);
    }
  }

  // ========================================
  // PROFILE MANAGEMENT
  // ========================================

  Future<AuthResult> updateProfile({
    required String name,
    required String academicYear,
    required String semester,
  }) async {
    try {
      _setLoading(true);
      _lastError = null;

      if (_currentUser == null) {
        return AuthResult(success: false, message: 'No user logged in');
      }

      if (name.trim().isEmpty) {
        return AuthResult(success: false, message: 'Name cannot be empty');
      }
      if (academicYear.trim().isEmpty) {
        return AuthResult(success: false, message: 'Academic year cannot be empty');
      }
      if (semester.trim().isEmpty) {
        return AuthResult(success: false, message: 'Semester cannot be empty');
      }

      UserModelSQLite updatedUser = UserModelSQLite(
        id: _currentUser!.id,
        name: name.trim(),
        email: _currentUser!.email,
        password: _currentUser!.password,
        academicYear: academicYear.trim(),
        semester: semester.trim(),
        createdAt: _currentUser!.createdAt,
      );

      int result = await _db.updateUser(updatedUser);
      if (result > 0) {
        _currentUser = updatedUser;
        return AuthResult(
          success: true,
          message: 'Profile updated successfully',
          user: updatedUser,
        );
      } else {
        return AuthResult(
          success: false,
          message: 'Failed to update profile',
        );
      }
    } catch (e) {
      _lastError = 'Profile update failed: $e';
      return AuthResult(
        success: false,
        message: 'An error occurred while updating profile',
      );
    } finally {
      _setLoading(false);
    }
  }

  Future<AuthResult> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      _setLoading(true);
      _lastError = null;

      if (_currentUser == null) {
        return AuthResult(success: false, message: 'No user logged in');
      }

      if (!_currentUser!.verifyPassword(currentPassword)) {
        return AuthResult(success: false, message: 'Current password is incorrect');
      }

      if (newPassword.length < 6) {
        return AuthResult(success: false, message: 'New password must be at least 6 characters');
      }

      if (newPassword != confirmPassword) {
        return AuthResult(success: false, message: 'New passwords do not match');
      }

      UserModelSQLite updatedUser = UserModelSQLite(
        id: _currentUser!.id,
        name: _currentUser!.name,
        email: _currentUser!.email,
        password: UserModelSQLite.hashPassword(newPassword),
        academicYear: _currentUser!.academicYear,
        semester: _currentUser!.semester,
        createdAt: _currentUser!.createdAt,
      );

      int result = await _db.updateUser(updatedUser);
      if (result > 0) {
        _currentUser = updatedUser;
        return AuthResult(
          success: true,
          message: 'Password changed successfully',
          user: updatedUser,
        );
      } else {
        return AuthResult(
          success: false,
          message: 'Failed to change password',
        );
      }
    } catch (e) {
      _lastError = 'Password change failed: $e';
      return AuthResult(
        success: false,
        message: 'An error occurred while changing password',
      );
    } finally {
      _setLoading(false);
    }
  }

  // ========================================
  // ACCOUNT MANAGEMENT
  // ========================================

  Future<AuthResult> deleteAccount({required String password}) async {
    try {
      _setLoading(true);
      _lastError = null;

      if (_currentUser == null) {
        return AuthResult(success: false, message: 'No user logged in');
      }

      if (!_currentUser!.verifyPassword(password)) {
        return AuthResult(success: false, message: 'Password is incorrect');
      }

      int result = await _db.deleteUser(_currentUser!.id as int);
      if (result > 0) {
        await _clearUserSession();
        _currentUser = null;

        return AuthResult(success: true, message: 'Account deleted successfully');
      } else {
        return AuthResult(success: false, message: 'Failed to delete account');
      }
    } catch (e) {
      _lastError = 'Account deletion failed: $e';
      return AuthResult(
        success: false,
        message: 'An error occurred while deleting account',
      );
    } finally {
      _setLoading(false);
    }
  }


  // ========================================
  // UTILITY METHODS
  // ========================================

  Future<bool> isEmailAvailable(String email) async {
    try {
      UserModelSQLite? user = await _db.getUser(email.trim().toLowerCase());
      return user == null;
    } catch (_) {
      return false;
    }
  }

  Future<void> refreshUser() async {
    if (_currentUser != null) {
      try {
        UserModelSQLite? refreshedUser = await _db.getUserById(_currentUser!.id);
        if (refreshedUser != null) {
          _currentUser = refreshedUser;
          notifyListeners();
        }
      } catch (e) {
        debugPrint('Error refreshing user: $e');
      }
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  AuthResult _validateSignUpInput(
      String email, String password, String name, String academicYear, String semester) {
    if (name.trim().isEmpty) {
      return AuthResult(success: false, message: 'Please enter your name');
    }
    if (email.trim().isEmpty) {
      return AuthResult(success: false, message: 'Please enter your email');
    }
    if (!_isValidEmail(email.trim())) {
      return AuthResult(success: false, message: 'Please enter a valid email address');
    }
    if (password.isEmpty) {
      return AuthResult(success: false, message: 'Please enter a password');
    }
    if (password.length < 6) {
      return AuthResult(success: false, message: 'Password must be at least 6 characters');
    }
    if (academicYear.trim().isEmpty) {
      return AuthResult(success: false, message: 'Please enter your academic year');
    }
    if (semester.trim().isEmpty) {
      return AuthResult(success: false, message: 'Please enter your semester');
    }
    return AuthResult(success: true, message: '');
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  Future<void> _saveUserSession(String userId, bool rememberMe) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('current_user_id', userId);
      await prefs.setString('remember_me', rememberMe.toString());
      await prefs.setString('last_login', DateTime.now().toIso8601String());
    } catch (e) {
      debugPrint('Error saving user session: $e');
    }
  }

  Future<void> _clearUserSession() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove('current_user_id');
      await prefs.remove('remember_me');
      await prefs.remove('last_login');
    } catch (e) {
      debugPrint('Error clearing user session: $e');
    }
  }

  Future<void> _updateLastLoginTime() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('last_login', DateTime.now().toIso8601String());
    } catch (e) {
      debugPrint('Error updating last login time: $e');
    }
  }

  Future<DateTime?> getLastLoginTime() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? lastLogin = prefs.getString('last_login');
      if (lastLogin != null) return DateTime.parse(lastLogin);
    } catch (e) {
      debugPrint('Error getting last login time: $e');
    }
    return null;
  }

  Future<bool> isRememberMeEnabled() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      return prefs.getString('remember_me') == 'true';
    } catch (e) {
      debugPrint('Error checking remember me status: $e');
    }
    return false;
  }

  bool isPasswordStrong(String password) {
    if (password.length < 8) return false;

    bool hasUppercase = password.contains(RegExp(r'[A-Z]'));
    bool hasLowercase = password.contains(RegExp(r'[a-z]'));
    bool hasDigits = password.contains(RegExp(r'[0-9]'));
    bool hasSpecial = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));

    return hasUppercase && hasLowercase && hasDigits && hasSpecial;
  }

  String getPasswordStrengthText(String password) {
    if (password.isEmpty) return '';
    if (password.length < 6) return 'Too short';
    if (password.length < 8) return 'Weak';
    if (!isPasswordStrong(password)) return 'Medium';
    return 'Strong';
  }

  Color getPasswordStrengthColor(String password) {
    String strength = getPasswordStrengthText(password);
    switch (strength) {
      case 'Too short':
      case 'Weak':
        return Colors.red;
      case 'Medium':
        return Colors.orange;
      case 'Strong':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  void clearError() {
    _lastError = null;
    notifyListeners();
  }
}

// ========================================
// AUTH RESULT CLASS
// ========================================

class AuthResult {
  final bool success;
  final String message;
  final UserModelSQLite? user;
  final Map<String, dynamic>? data;

  AuthResult({
    required this.success,
    required this.message,
    this.user,
    this.data,
  });

  @override
  String toString() {
    return 'AuthResult{success: $success, message: $message, user: ${user?.name}}';
  }
}

// ========================================
// AUTH EXTENSION FOR CONVENIENCE
// ========================================

extension AuthProviderExtension on AuthProviderSQLite {
  String get userInitials {
    if (currentUser == null || currentUser!.name.isEmpty) return 'U';
    List<String> nameParts = currentUser!.name.split(' ');
    if (nameParts.length >= 2) {
      return '${nameParts[0][0]}${nameParts[1][0]}'.toUpperCase();
    }
    return currentUser!.name[0].toUpperCase();
  }

  String get formattedMemberSince {
    if (currentUser?.createdAt == null) return '';
    DateTime createdAt = currentUser!.createdAt;
    Duration difference = DateTime.now().difference(createdAt);

    if (difference.inDays < 30) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays < 365) {
      int months = (difference.inDays / 30).floor();
      return '$months month${months > 1 ? 's' : ''} ago';
    } else {
      int years = (difference.inDays / 365).floor();
      return '$years year${years > 1 ? 's' : ''} ago';
    }
  }

  bool get isProfileComplete {
    return currentUser != null &&
        currentUser!.name.isNotEmpty &&
        currentUser!.academicYear.isNotEmpty &&
        currentUser!.semester.isNotEmpty;
  }
}
