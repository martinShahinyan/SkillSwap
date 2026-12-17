import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.outlined = false,
    this.icon,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool outlined;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: outlined
            ? OutlinedButton.icon(
                onPressed: onPressed,
                icon: icon == null ? const SizedBox.shrink() : Icon(icon),
                label: Text(label),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.border),
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              )
            : ElevatedButton.icon(
                onPressed: onPressed,
                icon: icon == null ? const SizedBox.shrink() : Icon(icon),
                label: Text(label),
              ),
      );
}
