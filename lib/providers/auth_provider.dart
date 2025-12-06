import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import '../db/database_helper.dart';

class AuthProvider with ChangeNotifier {
  int? _userId;
  String? _email;

  int? get userId => _userId;
  String? get email => _email;
  bool get isAuthenticated => _userId != null;

  /// Register a new user
  Future<void> register(String name, String email, String password) async {
    final db = await DatabaseHelper.instance.database;

    try {
      final id = await db.insert(
        DatabaseHelper.tableUsers,
        {
          'name': name,
          'email': email,
          'password': password,
        },
      );

      _userId = id;
      _email = email;

      notifyListeners();
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw ('Email already in use');
      } else {
        rethrow;
      }
    }
  }

  /// Login user
  Future<void> login(String email, String password) async {
    final db = await DatabaseHelper.instance.database;

    final res = await db.query(
      DatabaseHelper.tableUsers,
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );

    if (res.isNotEmpty) {
      _userId = res.first['id'] as int?;
      _email = res.first['email'] as String?;

      notifyListeners();
    } else {
      throw ('Invalid credentials');
    }
  }
  Future<void> logout() async {
    _userId = null;
    _email = null;
    notifyListeners();
  }

  Future<String> getUsername() async {
    if (_email == null) return "";

    final db = await DatabaseHelper.instance.database;

    final res = await db.query(
      DatabaseHelper.tableUsers,
      columns: ['name'],
      where: 'email = ?',
      whereArgs: [_email],
    );

    if (res.isNotEmpty) {
      return res.first['name'] as String;
    }

    return "";
  }

  Future<void> tryAutoLogin() async {
    _userId = null;
    await Future.delayed(const Duration(milliseconds: 300));
  }
}
