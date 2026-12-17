import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skillswap/database/database_helper.dart';
import 'package:skillswap/models/skill.dart';
import 'package:skillswap/models/user.dart';
import 'package:skillswap/services/auth_service.dart';
import 'package:skillswap/services/matching_service.dart';
import 'package:skillswap/services/skill_service.dart';
import 'package:skillswap/services/user_service.dart';

void main() {
  late Directory tempDirectory;
  late DatabaseHelper database;
  late AuthService auth;
  late UserService users;
  late SkillService skills;

  setUpAll(DatabaseHelper.initialize);
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    tempDirectory = await Directory.systemTemp.createTemp('skillswap-test-');
    database = DatabaseHelper.forTesting(
      databasePath: p.join(tempDirectory.path, 'test.db'),
    );
    auth = AuthService(database);
    users = UserService(database);
    skills = SkillService(database);
  });
  tearDown(() async {
    await database.close();
    await tempDirectory.delete(recursive: true);
  });

  test('registration hashes passwords and authenticates a persisted user',
      () async {
    final id = await auth.register(
      name: 'Թեստ Օգտատեր',
      email: 'test@example.com',
      password: 'secret123',
    );
    final stored = await database.userByEmail('test@example.com');

    expect(id, greaterThan(0));
    expect(stored!['password_hash'], isNot('secret123'));
    expect(stored['password_hash'].toString().split(r'$'), hasLength(2));
    expect(await auth.currentUserId(), id);
    expect(await auth.login('TEST@example.com', 'secret123'), id);
    await expectLater(
        auth.login('test@example.com', 'wrong123'), throwsStateError);
    await expectLater(
      auth.register(
        name: 'Այլ անուն',
        email: 'test@example.com',
        password: 'secret123',
      ),
      throwsStateError,
    );
  });

  test('profile edits, skill CRUD and category-aware search persist', () async {
    final ownerId = await auth.register(
      name: 'Անի',
      email: 'ani@example.com',
      password: 'secret123',
    );
    await users.updateProfile(ownerId, {
      'city': 'Երևան',
      'bio': 'Նկարագրություն',
      'telegram': '@ani',
    });
    await skills.add(
      userId: ownerId,
      name: 'Python',
      category: 'teaching',
      level: 'advanced',
    );
    await expectLater(
      skills.add(
        userId: ownerId,
        name: 'python',
        category: 'teaching',
        level: 'beginner',
      ),
      throwsA(anything),
    );

    final profile = await users.getUser(ownerId);
    expect(profile!.city, 'Երևան');
    expect(profile.bio, 'Նկարագրություն');
    expect(profile.telegram, '@ani');
    expect(profile.teaching.single.name, 'Python');
    expect(profile.teaching.single.level, 'advanced');
    expect(
        await database.searchUsersBySkill(query: 'pyTH', category: 'teaching'),
        hasLength(1));
    expect(
        await database.searchUsersBySkill(
            query: 'Python', category: 'learning'),
        isEmpty);

    await skills.delete(profile.teaching.single.id, ownerId);
    expect((await users.getUser(ownerId))!.teaching, isEmpty);
    await auth.logout();
    expect(await auth.currentUserId(), isNull);
  });

  test('seed records are inserted once and user deletion cascades to skills',
      () async {
    final seeded = DatabaseHelper.forTesting(
      databasePath: p.join(tempDirectory.path, 'seeded.db'),
      seedSampleData: true,
    );
    final people = await seeded.allUsers();
    expect(people, hasLength(6));
    final sampleId = people.first['id'] as int;
    expect(await seeded.skillsFor(sampleId), isNotEmpty);
    await seeded.deleteUser(sampleId);
    expect(await seeded.skillsFor(sampleId), isEmpty);
    await seeded.close();
  });

  test('recommendations rank mutual exchanges and omit the current user', () {
    const python = Skill(
        id: 1,
        userId: 1,
        name: 'Python',
        category: 'teaching',
        level: 'beginner');
    const design = Skill(
        id: 2,
        userId: 1,
        name: 'Design',
        category: 'learning',
        level: 'beginner');
    const reciprocalDesign = Skill(
        id: 3,
        userId: 2,
        name: 'Design',
        category: 'teaching',
        level: 'beginner');
    const reciprocalPython = Skill(
        id: 4,
        userId: 2,
        name: 'Python',
        category: 'learning',
        level: 'beginner');
    const unrelated = Skill(
        id: 5,
        userId: 3,
        name: 'Guitar',
        category: 'teaching',
        level: 'beginner');
    const learner = User(
        id: 1,
        name: 'Ա',
        email: 'a@example.com',
        teaching: [python],
        learning: [design]);
    const partner = User(
        id: 2,
        name: 'Բ',
        email: 'b@example.com',
        teaching: [reciprocalDesign],
        learning: [reciprocalPython]);
    const other =
        User(id: 3, name: 'Գ', email: 'c@example.com', teaching: [unrelated]);

    expect(MatchingService.compatibility(learner, partner), 100);
    expect(MatchingService.recommendations(learner, [other, learner, partner]),
        [partner, other]);
  });
}
