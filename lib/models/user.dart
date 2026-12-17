import 'skill.dart';

class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    this.city = '',
    this.bio = '',
    this.telegram = '',
    this.viber = '',
    this.whatsapp = '',
    this.avatarPath,
    this.teaching = const [],
    this.learning = const [],
  });
  final int id;
  final String name;
  final String email;
  final String city;
  final String bio;
  final String telegram;
  final String viber;
  final String whatsapp;
  final String? avatarPath;
  final List<Skill> teaching;
  final List<Skill> learning;

  factory User.fromMap(
    Map<String, Object?> map, {
    List<Skill> teaching = const [],
    List<Skill> learning = const [],
  }) =>
      User(
        id: map['id'] as int,
        name: map['name'] as String,
        email: map['email'] as String,
        city: map['city'] as String? ?? '',
        bio: map['bio'] as String? ?? '',
        telegram: map['telegram'] as String? ?? '',
        viber: map['viber'] as String? ?? '',
        whatsapp: map['whatsapp'] as String? ?? '',
        avatarPath: map['avatar_path'] as String?,
        teaching: teaching,
        learning: learning,
      );

  User withSkills(List<Skill> teach, List<Skill> learn) => User(
        id: id,
        name: name,
        email: email,
        city: city,
        bio: bio,
        telegram: telegram,
        viber: viber,
        whatsapp: whatsapp,
        avatarPath: avatarPath,
        teaching: teach,
        learning: learn,
      );
}
