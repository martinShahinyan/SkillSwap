import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({required this.auth, required this.users});
  final AuthService auth;
  final UserService users;
  User? user;
  bool loading = true;
  String? error;
  bool get isAuthenticated => user != null;

  Future<void> initialize() async {
    try {
      final id = await auth.currentUserId();
      if (id != null) user = await users.getUser(id);
      if (id != null && user == null) await auth.logout();
    } catch (_) {
      error = 'Չհաջողվեց բացել տվյալները';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    error = null;
    try {
      final id = await auth.login(email, password);
      user = await users.getUser(id);
      notifyListeners();
    } catch (e) {
      error = e.toString().replaceFirst('Bad state: ', '');
      notifyListeners();
      rethrow;
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    String contact = '',
  }) async {
    error = null;
    try {
      final id = await auth.register(
        name: name,
        email: email,
        password: password,
        contact: contact,
      );
      user = await users.getUser(id);
      notifyListeners();
    } catch (e) {
      error = e.toString().replaceFirst('Bad state: ', '');
      notifyListeners();
      rethrow;
    }
  }

  Future<void> refresh() async {
    final current = user;
    if (current != null) {
      user = await users.getUser(current.id);
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await auth.logout();
    user = null;
    notifyListeners();
  }
}
