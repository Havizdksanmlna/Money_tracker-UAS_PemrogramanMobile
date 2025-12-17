import 'package:hive/hive.dart';

part 'user.g.dart'; // ✅ File akan di-generate

@HiveType(typeId: 1) // ✅ typeId berbeda dengan Transaction (typeId: 0)
class User extends HiveObject {
  @HiveField(0)
  final String username;

  @HiveField(1)
  final String password;

  @HiveField(2)
  final String? fullName;

  @HiveField(3)
  final DateTime createdAt;

  User({
    required this.username,
    required this.password,
    this.fullName,
    required this.createdAt,
  });

  // Convert to Map for Hive (masih berguna untuk backup)
  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'password': password,
      'fullName': fullName,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Create from Map
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      username: map['username'],
      password: map['password'],
      fullName: map['fullName'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}