import 'package:flutter/foundation.dart';

import '../services/skill_service.dart';

class SkillProvider extends ChangeNotifier {
  SkillProvider(this.service);
  final SkillService service;
  bool loading = false;

  Future<void> add({
    required int userId,
    required String name,
    required String category,
    required String level,
  }) async {
    loading = true;
    notifyListeners();
    try {
      await service.add(
        userId: userId,
        name: name,
        category: category,
        level: level,
      );
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> delete(int skillId, int userId) async {
    loading = true;
    notifyListeners();
    try {
      await service.delete(skillId, userId);
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
