class Skill {
  const Skill({
    required this.id,
    required this.userId,
    required this.name,
    required this.category,
    required this.level,
  });
  final int id;
  final int userId;
  final String name;
  final String category;
  final String level;

  factory Skill.fromMap(Map<String, Object?> map) => Skill(
        id: map['id'] as int,
        userId: map['user_id'] as int,
        name: map['skill_name'] as String,
        category: map['category'] as String,
        level: map['level'] as String? ?? 'beginner',
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'skill_name': name,
        'category': category,
        'level': level,
      };
}
