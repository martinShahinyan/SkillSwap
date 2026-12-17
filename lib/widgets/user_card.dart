import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../models/skill.dart';
import '../models/user.dart';
import '../theme/app_colors.dart';

class UserCard extends StatelessWidget {
  const UserCard({
    super.key,
    required this.user,
    required this.onTap,
    this.compatibility,
  });
  final User user;
  final VoidCallback onTap;
  final int? compatibility;
  @override
  Widget build(BuildContext context) => Card(
        color: AppColors.background,
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(11),
          side: const BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(11),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 27,
                  backgroundColor: AppColors.input,
                  foregroundImage: user.avatarPath != null &&
                          File(user.avatarPath!).existsSync()
                      ? FileImage(File(user.avatarPath!))
                      : null,
                  child: user.avatarPath == null ||
                          !File(user.avatarPath!).existsSync()
                      ? const Icon(Icons.person_outline,
                          color: AppColors.primary)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        ),
                      ),
                      Text(
                        'Սովորեցնում է՝ ${_names(user.teaching)}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.25,
                          color: AppColors.text,
                        ),
                      ),
                      Text(
                        'Ուզում է սովորել՝ ${_names(user.learning)}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.25,
                          color: AppColors.text,
                        ),
                      ),
                      if (compatibility != null && compatibility! > 0)
                        Text(
                          'Համապատասխանություն՝ ${compatibility!}%',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.secondary,
                          ),
                        ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.primary),
              ],
            ),
          ),
        ),
      );
  String _names(List<Skill> skills) =>
      skills.isEmpty ? '—' : skills.map((s) => s.name).join(', ');
}
