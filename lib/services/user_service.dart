import '../database/database_helper.dart';
import '../models/skill.dart';
import '../models/user.dart';

class UserService {
  UserService(this.db);
  final DatabaseHelper db;

  Future<User?> getUser(int id) async {
    final row = await db.userById(id);
    if (row == null) return null;
    return _withSkills(row);
  }

  Future<List<User>> getAllUsers() async {
    final rows = await db.allUsers();
    final users = <User>[];
    for (final row in rows) {
      users.add(await _withSkills(row));
    }
    return users;
  }

  Future<User> _withSkills(Map<String, Object?> row) async {
    final id = row['id'] as int;
    final skills = (await db.skillsFor(id)).map(Skill.fromMap).toList();
    return User.fromMap(
      row,
      teaching: skills.where((s) => s.category == 'teaching').toList(),
      learning: skills.where((s) => s.category == 'learning').toList(),
    );
  }

  Future<void> updateProfile(int id, Map<String, Object?> values) async {
    await db.updateUser(id, values);
  }
}
