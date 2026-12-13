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
    this.comfortable = false,
  });

  final String label;
  final bool active;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool dense;

  /// Larger padding and a 38px minimum height, for chip grids that are a
  /// primary tap target (genre pickers, filters). Leaves dense and default
  /// chips — compact sort/mood rows — untouched.
  final bool comfortable;

  @override
  Widget build(BuildContext context) {
    final fg = active ? const Color(0xFF08100F) : AppColors.muted;
    final hPad = comfortable
        ? 15.0
        : dense
        ? 9.0
        : 11.0;
    final vPad = comfortable
        ? 9.0
        : dense
        ? 5.0
        : 7.0;
    final fontSize = comfortable
        ? 11.5
        : dense
        ? 9.0
        : 10.5;

    return Material(
      color: active ? AppColors.primary : AppColors.surfaceAlt,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Container(
          constraints: comfortable ? const BoxConstraints(minHeight: 38) : null,
          padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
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
                Icon(
                  icon,
                  size: comfortable
                      ? 13
                      : dense
                      ? 10
                      : 12,
                  color: fg,
                ),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: fontSize,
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
