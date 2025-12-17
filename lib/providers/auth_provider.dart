import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/user_database_helper.dart';

class AuthProvider with ChangeNotifier {
  bool _isLoggedIn = false;
  String? _username;
  String? _fullName;
  bool _isLoading = true;

  bool get isLoggedIn => _isLoggedIn;
  String? get username => _username;
  String? get fullName => _fullName;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _checkLoginStatus();
  }

  // Check login status from SharedPreferences
  Future<void> _checkLoginStatus() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
      _username = prefs.getString('username');
      _fullName = prefs.getString('fullName');

      print('🔐 Auth: isLoggedIn=$_isLoggedIn, username=$_username');
    } catch (e) {
      print('❌ Auth Error: $e');
      _isLoggedIn = false;
      _username = null;
      _fullName = null;
    }

    _isLoading = false;
    notifyListeners();
  }

  // Register new user
  Future<String?> register(String username, String password, String fullName) async {
    try {
      // Validate input
      if (username.length < 3) {
        return 'Username minimal 3 karakter';
      }
      if (password.length < 6) {
        return 'Password minimal 6 karakter';
      }

      // Check if username exists
      final exists = await UserDatabaseHelper.usernameExists(username);
      if (exists) {
        return 'Username sudah digunakan';
      }

      // Create new user
      final user = User(
        username: username,
        password: password,
        fullName: fullName.isEmpty ? null : fullName,
        createdAt: DateTime.now(),
      );

      // Save to database
      final success = await UserDatabaseHelper.registerUser(user);

      if (success) {
        print('✅ Registration successful: $username');
        return null; // No error
      } else {
        return 'Gagal mendaftar, coba lagi';
      }
    } catch (e) {
      print('❌ Register error: $e');
      return 'Terjadi kesalahan: $e';
    }
  }

  // Login
  Future<String?> login(String username, String password) async {
    try {
      // Simulasi delay
      await Future.delayed(const Duration(seconds: 1));

      // Try login from database
      final user = await UserDatabaseHelper.loginUser(username, password);

      if (user != null) {
        // Save to SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);
        await prefs.setString('username', username);
        if (user.fullName != null) {
          await prefs.setString('fullName', user.fullName!);
        }

        _isLoggedIn = true;
        _username = username;
        _fullName = user.fullName;
        notifyListeners();

        print('✅ Login successful: $username');
        return null; // No error
      } else {
        print('❌ Login failed: Invalid credentials');
        return 'Username atau password salah';
      }
    } catch (e) {
      print('❌ Login error: $e');
      return 'Terjadi kesalahan: $e';
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('isLoggedIn');
      await prefs.remove('username');
      await prefs.remove('fullName');

      _isLoggedIn = false;
      _username = null;
      _fullName = null;
      notifyListeners();

      print('✅ Logout successful');
    } catch (e) {
      print('❌ Logout error: $e');
    }
  }
}