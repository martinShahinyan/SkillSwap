import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/database_helper.dart';

class AuthService {
  AuthService(this.db);
  final DatabaseHelper db;
  static const _sessionKey = 'authenticated_user_id';

  String _hash(String password, String salt) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();

  Future<int> register({
    required String name,
    required String email,
    required String password,
    String contact = '',
  }) async {
    if (await db.userByEmail(email) != null) {
      throw StateError('Այս էլ. հասցեն արդեն գրանցված է');
    }
    final random = Random.secure();
    final salt = List<int>.generate(
      16,
      (_) => random.nextInt(256),
    ).map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
    final contactParts = contact.trim().split(RegExp(r'\s+'));
    final id = await db.insertUser({
      'name': name.trim(),
      'email': email.trim().toLowerCase(),
      'password_hash': '$salt\$${_hash(password, salt)}',
      'city': 'Երևան',
      'bio': '',
      'telegram': contactParts.isNotEmpty && contact.startsWith('@')
          ? contact.trim()
          : '',
      'viber': contactParts.isNotEmpty && !contact.startsWith('@')
          ? contact.trim()
          : '',
      'whatsapp': '',
      'created_at': DateTime.now().toIso8601String(),
    });
    await _saveSession(id);
    return id;
  }

  Future<int> login(String email, String password) async {
    final row = await db.userByEmail(email);
    if (row == null) {
      throw StateError('Էլ. հասցեն կամ գաղտնաբառը սխալ է');
    }
    final stored = row['password_hash'] as String;
    final parts = stored.split(r'$');
    if (parts.length != 2 || _hash(password, parts[0]) != parts[1]) {
      throw StateError('Էլ. հասցեն կամ գաղտնաբառը սխալ է');
    }
    final id = row['id'] as int;
    await _saveSession(id);
    return id;
  }

  Future<void> _saveSession(int id) async {
    await (await SharedPreferences.getInstance()).setInt(_sessionKey, id);
  }

  Future<int?> currentUserId() async =>
      (await SharedPreferences.getInstance()).getInt(_sessionKey);
  Future<void> logout() async {
    await (await SharedPreferences.getInstance()).remove(_sessionKey);
  }
}
