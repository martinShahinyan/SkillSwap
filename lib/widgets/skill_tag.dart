import 'package:material_ui/material_ui.dart';

import '../models/skill.dart';
import '../theme/app_colors.dart';

class SkillTag extends StatelessWidget {
  const SkillTag({super.key, required this.skill, this.onDeleted});
  final Skill skill;
  final VoidCallback? onDeleted;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 8, bottom: 8),
        child: InputChip(
          label:
              Text(skill.name, style: const TextStyle(color: AppColors.text)),
          backgroundColor: AppColors.input,
          side: const BorderSide(color: AppColors.border),
          shape: const StadiumBorder(),
          onDeleted: onDeleted,
        ),
      );
}
