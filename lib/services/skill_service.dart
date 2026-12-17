import '../database/database_helper.dart';

class SkillService {
  SkillService(this.db);
  final DatabaseHelper db;
  Future<void> add({
    required int userId,
    required String name,
    required String category,
    required String level,
  }) async {
    await db.insertSkill({
      'user_id': userId,
      'skill_name': name.trim(),
      'category': category,
      'level': level,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> delete(int skillId, int userId) async {
    await db.deleteSkill(skillId, userId);
  }
}
