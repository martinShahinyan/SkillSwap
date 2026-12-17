import '../models/user.dart';

class MatchingService {
  static int compatibility(User current, User candidate) {
    final teach =
        current.teaching.map((s) => s.name.toLowerCase().trim()).toSet();
    final learn =
        current.learning.map((s) => s.name.toLowerCase().trim()).toSet();
    final theirTeach =
        candidate.teaching.map((s) => s.name.toLowerCase().trim()).toSet();
    final theirLearn =
        candidate.learning.map((s) => s.name.toLowerCase().trim()).toSet();
    final mutual = learn.intersection(theirTeach).length +
        teach.intersection(theirLearn).length;
    return (mutual * 50).clamp(0, 100).toInt();
  }

  static List<User> recommendations(User current, Iterable<User> candidates) =>
      candidates.where((u) => u.id != current.id).toList()
        ..sort(
          (a, b) =>
              compatibility(current, b).compareTo(compatibility(current, a)),
        );
}
