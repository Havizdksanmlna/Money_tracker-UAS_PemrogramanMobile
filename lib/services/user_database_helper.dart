import 'package:hive_flutter/hive_flutter.dart';
import '../models/user.dart';

class UserDatabaseHelper {
  static const String _boxName = 'users';
  static Box? _box;

  // Get box instance
  static Future<Box> _getBox() async {
    if (_box != null && _box!.isOpen) {
      return _box!;
    }
    _box = await Hive.openBox(_boxName);
    return _box!;
  }

  // Register new user
  static Future<bool> registerUser(User user) async {
    try {
      final box = await _getBox();

      // Check if username already exists
      if (box.containsKey(user.username)) {
        print('❌ Username already exists: ${user.username}');
        return false;
      }

      // Save user
      await box.put(user.username, user.toMap());
      print('✅ User registered: ${user.username}');
      return true;
    } catch (e) {
      print('❌ Register error: $e');
      return false;
    }
  }

  // Login user
  static Future<User?> loginUser(String username, String password) async {
    try {
      final box = await _getBox();

      // Check if user exists
      if (!box.containsKey(username)) {
        print('❌ User not found: $username');
        return null;
      }

      // Get user data
      final userData = box.get(username);
      if (userData == null) return null;

      final user = User.fromMap(Map<String, dynamic>.from(userData));

      // Check password
      if (user.password == password) {
        print('✅ Login successful: $username');
        return user;
      } else {
        print('❌ Wrong password for: $username');
        return null;
      }
    } catch (e) {
      print('❌ Login error: $e');
      return null;
    }
  }

  // Check if username exists
  static Future<bool> usernameExists(String username) async {
    try {
      final box = await _getBox();
      return box.containsKey(username);
    } catch (e) {
      print('❌ Check username error: $e');
      return false;
    }
  }

  // Get user by username
  static Future<User?> getUser(String username) async {
    try {
      final box = await _getBox();
      final userData = box.get(username);
      if (userData == null) return null;
      return User.fromMap(Map<String, dynamic>.from(userData));
    } catch (e) {
      print('❌ Get user error: $e');
      return null;
    }
  }

  // Get all users (for admin purposes)
  static Future<List<User>> getAllUsers() async {
    try {
      final box = await _getBox();
      final users = <User>[];

      for (var key in box.keys) {
        final userData = box.get(key);
        if (userData != null) {
          users.add(User.fromMap(Map<String, dynamic>.from(userData)));
        }
      }

      return users;
    } catch (e) {
      print('❌ Get all users error: $e');
      return [];
    }
  }
}