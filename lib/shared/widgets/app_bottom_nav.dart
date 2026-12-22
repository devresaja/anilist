import 'dart:ui';

import 'package:anilist/core/theme/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

class NavDestination {
  const NavDestination(this.labelKey, this.icon, this.activeIcon);
  final String labelKey;
  final IconData icon;
  final IconData activeIcon;
}

const kNavDestinations = <NavDestination>[
  NavDestination('nav_home', Icons.home_outlined, Icons.home_rounded),
  NavDestination('nav_explore', Icons.explore_outlined, Icons.explore_rounded),
  NavDestination(
    'nav_schedule',
    Icons.calendar_month_outlined,
    Icons.calendar_month_rounded,
  ),
  NavDestination(
    'nav_settings',
    Icons.settings_outlined,
    Icons.settings_rounded,
  ),
];

/// Floating pill navigation from the design file: the active destination
/// expands and shows its label, the rest stay as icons.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              height: 68,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < kNavDestinations.length; i++)
                    _NavItem(
                      destination: kNavDestinations[i],
                      active: i == index,
                      onTap: () => onSelect(i),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.active,
    required this.onTap,
  });

  final NavDestination destination;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: EdgeInsets.symmetric(
          horizontal: active ? 16 : 18,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: active ? AppColors.primarySoft : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              active ? destination.activeIcon : destination.icon,
              size: 20,
              color: active ? AppColors.primary : AppColors.muted,
            ),
            if (active) ...[
              const SizedBox(width: 7),
              Text(
                context.tr(destination.labelKey),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
