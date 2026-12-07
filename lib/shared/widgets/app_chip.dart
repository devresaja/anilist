import 'package:anilist/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Filter / genre chip used across Explore, Search and the filter sheet.
class AppChip extends StatelessWidget {
  const AppChip(
    this.label, {
    super.key,
    this.active = false,
    this.icon,
    this.onTap,
    this.dense = false,
  });

  final String label;
  final bool active;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final fg = active ? const Color(0xFF08100F) : AppColors.muted;
    return Material(
      color: active ? AppColors.primary : AppColors.surfaceAlt,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: dense ? 9 : 11,
            vertical: dense ? 5 : 7,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: active
                ? null
                : Border.all(color: AppColors.border, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: dense ? 10 : 12, color: fg),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: dense ? 9 : 10.5,
                  fontWeight: FontWeight.w800,
                  color: fg,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
