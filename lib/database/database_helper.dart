import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DatabaseHelper {
  DatabaseHelper._({this.databasePath, this.seedSampleData = true});
  static final DatabaseHelper instance = DatabaseHelper._();
  static Future<void>? _platformInitialization;
  final String? databasePath;
  final bool seedSampleData;
  Database? _database;
  Future<Database>? _openingDatabase;

  factory DatabaseHelper.forTesting({
    required String databasePath,
    bool seedSampleData = false,
  }) =>
      DatabaseHelper._(
        databasePath: databasePath,
        seedSampleData: seedSampleData,
      );

  static Future<void> initialize() =>
      _platformInitialization ??= _initializePlatformDatabase();

  static Future<void> _initializePlatformDatabase() async {
    if (Platform.isLinux) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    await initialize();
    return _openingDatabase ??= _openDatabase();
  }

  Future<Database> _openDatabase() async {
    final root = await getDatabasesPath();
    final opened = await openDatabase(
      databasePath ?? p.join(root, 'skillswap.db'),
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL, city TEXT NOT NULL DEFAULT '', bio TEXT NOT NULL DEFAULT '',
        telegram TEXT NOT NULL DEFAULT '', viber TEXT NOT NULL DEFAULT '', whatsapp TEXT NOT NULL DEFAULT '',
        avatar_path TEXT, created_at TEXT NOT NULL)''');
        await db.execute('''CREATE TABLE skills (
        id INTEGER PRIMARY KEY AUTOINCREMENT, user_id INTEGER NOT NULL,
        skill_name TEXT NOT NULL COLLATE NOCASE, category TEXT NOT NULL CHECK(category IN ('teaching','learning')),
        level TEXT NOT NULL DEFAULT 'beginner', created_at TEXT NOT NULL,
        FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE,
        UNIQUE(user_id, skill_name, category))''');
        if (seedSampleData) await _seed(db);
      },
    );
    _database = opened;
    return opened;
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
    _openingDatabase = null;
  }

  Future<void> _seed(DatabaseExecutor db) async {
    final now = DateTime.now().toIso8601String();
    final people = <Map<String, Object?>>[
      {
        'name': 'Անի Ա.',
        'email': 'sample.ani@skillswap.local',
        'city': 'Երևան',
        'bio': 'Սիրում եմ ստեղծագործել և նոր բաներ սովորել։',
        'telegram': '@ani_design',
        'viber': '+374 91 000 001',
      },
      {
        'name': 'Դավիթ Մ.',
        'email': 'sample.davit@skillswap.local',
        'city': 'Երևան',
        'bio': 'Լեզուների և լուսանկարչության սիրահար։',
        'telegram': '@davit_english',
      },
      {
        'name': 'Մարի Ս.',
        'email': 'sample.mari@skillswap.local',
        'city': 'Երևան',
        'bio': 'Լուսանկարիչ եմ և ծրագրավորում եմ սովորում։',
        'viber': '+374 91 000 003',
      },
      {
        'name': 'Արամ Կ.',
        'email': 'sample.aram@skillswap.local',
        'city': 'Երևան',
        'bio': 'Կիթառ եմ նվագում և դիզայն եմ ուսումնասիրում։',
        'whatsapp': '+374 91 000 004',
      },
      {
        'name': 'Լիլիթ Հ.',
        'email': 'sample.lilit@skillswap.local',
        'city': 'Երևան',
        'bio': 'Գրաֆիկական դիզայներ, նոր հմտությունների բացահայտող։',
        'telegram': '@lilit_art',
      },
      {
        'name': 'Տիգրան Ն.',
        'email': 'sample.tigran@skillswap.local',
        'city': 'Երևան',
        'bio': 'UI/UX դիզայներ և ծրագրավորման ուսանող։',
        'viber': '+374 91 000 006',
      },
    ];
    final ids = <int>[];
    for (final person in people) {
      ids.add(
        await db.insert('users', {
          ...person,
          'password_hash': 'sample-account-disabled',
          'created_at': now,
        }),
      );
    }
    final rows = <(int, String, String)>[
      (0, 'Գրաֆիկական դիզայն', 'teaching'),
      (0, 'Python', 'learning'),
      (0, 'Figma', 'teaching'),
      (1, 'Անգլերեն', 'teaching'),
      (1, 'Լուսանկարչություն', 'learning'),
      (2, 'Լուսանկարչություն', 'teaching'),
      (2, 'Ծրագրավորում', 'learning'),
      (3, 'Կիթառ', 'teaching'),
      (3, 'Դիզայն', 'learning'),
      (4, 'Գրաֆիկական դիզայն', 'teaching'),
      (4, 'SQL', 'learning'),
      (4, 'Python', 'learning'),
      (5, 'UI/UX դիզայն', 'teaching'),
      (5, 'JavaScript', 'learning'),
      (2, 'Python', 'teaching'),
      (3, 'Անգլերեն', 'learning'),
    ];
    for (final row in rows) {
      await db.insert('skills', {
        'user_id': ids[row.$1],
        'skill_name': row.$2,
        'category': row.$3,
        'level': 'intermediate',
        'created_at': now,
      });
    }
  }

  Future<int> insertUser(Map<String, Object?> values) async =>
      (await database).insert('users', values);
  Future<Map<String, Object?>?> userByEmail(String email) async {
    final rows = await (await database).query(
      'users',
      where: 'LOWER(email) = LOWER(?)',
      whereArgs: [email.trim()],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<Map<String, Object?>?> userById(int id) async {
    final rows = await (await database).query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<List<Map<String, Object?>>> allUsers() async =>
      (await database).query('users', orderBy: 'name COLLATE NOCASE');
  Future<int> updateUser(int id, Map<String, Object?> values) async =>
      (await database).update(
        'users',
        values,
        where: 'id = ?',
        whereArgs: [id],
      );
  Future<int> deleteUser(int id) async =>
      (await database).delete('users', where: 'id = ?', whereArgs: [id]);
  Future<List<Map<String, Object?>>> searchUsersBySkill({
    required String query,
    required String category,
  }) async =>
      (await database).rawQuery(
        '''SELECT DISTINCT users.* FROM users
           INNER JOIN skills ON skills.user_id = users.id
           WHERE skills.category = ? AND LOWER(skills.skill_name) LIKE LOWER(?)
           ORDER BY users.name COLLATE NOCASE''',
        [category, '%${query.trim()}%'],
      );
  Future<List<Map<String, Object?>>> skillsFor(int userId) async =>
      (await database).query(
        'skills',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'skill_name COLLATE NOCASE',
      );
  Future<int> insertSkill(Map<String, Object?> values) async => (await database)
      .insert('skills', values, conflictAlgorithm: ConflictAlgorithm.abort);
  Future<int> deleteSkill(int skillId, int userId) async =>
      (await database).delete(
        'skills',
        where: 'id = ? AND user_id = ?',
        whereArgs: [skillId, userId],
      );
}
