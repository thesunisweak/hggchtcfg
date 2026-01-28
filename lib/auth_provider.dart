import 'package:flutter/material.dart';
import 'package:realestatepro/database/database_helper.dart';
import 'package:realestatepro/models/user.dart';

class AuthProvider extends ChangeNotifier {
  User? currentUser;

  // ---------- LOGIN ----------
  Future<bool> login(String username, String password) async {
    final userMap = await DatabaseHelper.instance.getUserByUsername(username);
    if (userMap == null) return false;

    final isValid = userMap['password'] == password;
    final isActive = (userMap['isActive'] as int?) == 1;

    if (isValid && isActive) {
      currentUser = User.fromMap(userMap);
      notifyListeners();
      return true;
    }
    return false;
  }

  // ---------- REGISTER ----------
  Future<bool> register(String username, String password, {String role = 'realtor'}) async {
    final existingUser = await DatabaseHelper.instance.getUserByUsername(username);
    if (existingUser != null) return false;

    await DatabaseHelper.instance.insertUser({
      'username': username,
      'password': password,
      'role': role,
      'isActive': 1,
    });

    return true;
  }

  // ---------- LOGOUT ----------
  void logout() {
    currentUser = null;
    notifyListeners();
  }

  bool get isLoggedIn => currentUser != null;
  bool get isAdmin => currentUser?.isAdmin ?? false;
}