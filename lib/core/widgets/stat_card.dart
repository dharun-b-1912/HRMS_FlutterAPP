import 'package:flutter/material.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_radius.dart';
import 'package:hrms_app/app/theme/app_shadows.dart';

class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String? trendText;
  final IconData? icon;
  final bool isHero;
  final VoidCallback? onTap;

  const StatCard({
    super.key,
    required this.title,
    this.value = '0',
    this.trendText,
    this.icon,
    this.isHero = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isHero ? AppColors.primary : AppColors.surfaceWhite;
    final titleColor = isHero ? AppColors.primaryLight : AppColors.textSecondary;
    final valueColor = isHero ? AppColors.textOnPrimary : AppColors.textPrimary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.borderCard,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: AppRadius.borderCard,
            border: isHero ? null : Border.all(color: AppColors.borderLight),
            boxShadow: isHero ? AppShadows.heroShadows : AppShadows.cardShadows,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: titleColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (icon != null) ...[
                    const SizedBox(width: 4),
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: isHero ? AppColors.primaryDark : AppColors.scaffoldBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        size: 13,
                        color: isHero ? AppColors.textOnPrimary : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: valueColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (trendText != null) ...[
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isHero ? AppColors.primaryDark.withValues(alpha: 0.5) : AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.north_east_rounded,
                        size: 10,
                        color: isHero ? AppColors.textOnPrimary : AppColors.primary,
                      ),
                      const SizedBox(width: 2),
                      Flexible(
                        child: Text(
                          trendText!,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: isHero ? AppColors.textOnPrimary : AppColors.primary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
