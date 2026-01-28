import 'package:flutter/material.dart';
import 'package:realestatepro/database/database_helper.dart';
import 'package:realestatepro/models/user.dart';
import 'package:sqflite/sqflite.dart';

class AdminProvider extends ChangeNotifier {
  List<User> users = [];

  // ---------- LOAD USERS ----------
  Future<void> loadUsers() async {
    final data = await DatabaseHelper.instance.getAllUsers();
    users = data.map((e) => User.fromMap(e)).toList();
    notifyListeners();
  }

  // ---------- ADD USER ----------
  Future<bool> addUser(String username, String password, {String role = 'realtor'}) async {
    final existing = await DatabaseHelper.instance.getUserByUsername(username);
    if (existing != null) return false;

    await DatabaseHelper.instance.insertUser({
      'username': username,
      'password': password,
      'role': role,
      'isActive': 1,
    });

    await loadUsers();
    return true;
  }

  // ---------- UPDATE USER ----------
  Future<void> updateUser(User user) async {
    await DatabaseHelper.instance.updateUser(user.toMap(), user.id!);
    await loadUsers();
  }

  // ---------- DELETE USER ----------
  Future<void> deleteUser(int id) async {
    await DatabaseHelper.instance.deleteUser(id);
    await loadUsers();
  }

  // ---------- STATISTICS ----------
  Future<Map<String, int>> getStatistics() async {
    final db = await DatabaseHelper.instance.database;

    final objectCount = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM objects')) ?? 0;
    final clientCount = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM clients')) ?? 0;
    final dealCount = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM deals')) ?? 0;

    return {
      'objects': objectCount,
      'clients': clientCount,
      'deals': dealCount,
    };
  }
}