import 'package:anilist/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

class ScorePill extends StatelessWidget {
  const ScorePill(
    this.score, {
    super.key,
    this.compact = false,
    this.onDark = true,
  });

  final double? score;
  final bool compact;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final value = score;
    if (value == null || value <= 0) return const SizedBox.shrink();

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: onDark ? const Color(0xFF0B0C0D) : AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.star_rounded,
            size: compact ? 10 : 12,
            color: AppColors.gold,
          ),
          const SizedBox(width: 3),
          Text(
            value.toStringAsFixed(2),
            style: TextStyle(
              fontSize: compact ? 9 : 10.5,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}
