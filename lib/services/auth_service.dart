import 'package:crypto/crypto.dart';
import 'dart:convert';
import '../models/user.dart';
import 'database_helper.dart';

class AuthService {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  String _hashPassword(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  Future<bool> register(
    String email,
    String password,
    String role,
    String businessName,
  ) async {
    try {
      // Check if email already exists
      final existingUser = await _databaseHelper.getUserByEmail(email);
      if (existingUser != null) {
        return false; // Email already exists
      }

      final hashedPassword = _hashPassword(password);
      final user = User(
        email: email,
        password: hashedPassword,
        role: role,
        businessName: businessName,
        createdAt: DateTime.now(),
      );

      await _databaseHelper.insertUser(user);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<User?> login(String email, String password) async {
    try {
      final user = await _databaseHelper.getUserByEmail(email);
      
      if (user == null) {
        return null; // User not found
      }

      final hashedPassword = _hashPassword(password);
      
      if (user.password == hashedPassword) {
        return user; // Login successful
      }
      
      return null; // Password incorrect
    } catch (e) {
      return null;
    }
  }

  Future<bool> emailExists(String email) async {
    final user = await _databaseHelper.getUserByEmail(email);
    return user != null;
  }
}
