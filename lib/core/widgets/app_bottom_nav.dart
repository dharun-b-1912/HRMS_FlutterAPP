import 'package:flutter/material.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_dimensions.dart';
import 'package:hrms_app/shared/models/user_role.dart';

class AppBottomNavItem {
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String route;

  const AppBottomNavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.route,
  });
}

class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final UserRole role;

  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.role,
  });

  static const List<AppBottomNavItem> navItems = [
    AppBottomNavItem(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
      route: '/app/dashboard',
    ),
    AppBottomNavItem(
      label: 'Work',
      icon: Icons.work_outline_rounded,
      selectedIcon: Icons.work_rounded,
      route: '/app/attendance',
    ),
    AppBottomNavItem(
      label: 'Menu',
      icon: Icons.menu_rounded,
      selectedIcon: Icons.menu_rounded,
      route: '/app/menu',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceWhite,
        border: Border(top: BorderSide(color: AppColors.borderLight, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: AppDimensions.bottomNavHeight,
          child: Row(
            children: List.generate(navItems.length, (index) {
              final item = navItems[index];
              final isActive = currentIndex == index;

              return Expanded(
                child: InkWell(
                  onTap: () => onTap(index),
                  splashColor: AppColors.primary.withValues(alpha: 0.08),
                  highlightColor: Colors.transparent,
                  child: Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: EdgeInsets.symmetric(
                        horizontal: isActive ? 12 : 6,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isActive ? AppColors.primarySurface : Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isActive ? item.selectedIcon : item.icon,
                            size: 20,
                            color: isActive ? AppColors.primary : AppColors.textSecondary,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                              color: isActive ? AppColors.primary : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
