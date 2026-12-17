import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../services/user_service.dart';

class UserProvider extends ChangeNotifier {
  UserProvider(this.service);
  final UserService service;
  List<User> users = [];
  bool loading = false;
  String? error;
  Future<void> load() async {
    loading = true;
    notifyListeners();
    try {
      users = await service.getAllUsers();
      error = null;
    } catch (_) {
      error = 'Չհաջողվեց բեռնել օգտատերերին';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  List<User> search(String query, {required bool teaching}) {
    final q = query.trim().toLowerCase();
    return users.where((u) {
      final skills = teaching ? u.teaching : u.learning;
      return skills.isNotEmpty &&
          (q.isEmpty || skills.any((s) => s.name.toLowerCase().contains(q)));
    }).toList();
  }
}
