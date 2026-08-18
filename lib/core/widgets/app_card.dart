import 'package:flutter/material.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_radius.dart';
import 'package:hrms_app/app/theme/app_shadows.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';

enum AppCardVariant { defaultCard, interactive, flat, emphasis }

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Border? border;
  final List<BoxShadow>? boxShadow;
  final BorderRadius? borderRadius;
  final bool isHero;
  final Color? accentColor;
  final AppCardVariant variant;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.backgroundColor,
    this.border,
    this.boxShadow,
    this.borderRadius,
    this.isHero = false,
    this.accentColor,
    this.variant = AppCardVariant.defaultCard,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveRadius = borderRadius ?? AppRadius.borderCard;

    Color getEffectiveBg() {
      if (isHero) return AppColors.primary;
      if (backgroundColor != null) return backgroundColor!;
      switch (variant) {
        case AppCardVariant.emphasis:
          return AppColors.surfaceSubtle;
        case AppCardVariant.defaultCard:
        case AppCardVariant.interactive:
        case AppCardVariant.flat:
          return AppColors.surfaceWhite;
      }
    }

    Border? getEffectiveBorder() {
      if (isHero) return null;
      if (border != null) return border;
      switch (variant) {
        case AppCardVariant.emphasis:
          return Border.all(color: AppColors.borderLight, width: 1.5);
        case AppCardVariant.defaultCard:
        case AppCardVariant.interactive:
        case AppCardVariant.flat:
          return Border.all(color: AppColors.borderLight, width: 1);
      }
    }

    List<BoxShadow>? getEffectiveShadow() {
      if (isHero) return AppShadows.heroShadows;
      if (boxShadow != null) return boxShadow;
      switch (variant) {
        case AppCardVariant.flat:
          return null;
        case AppCardVariant.defaultCard:
        case AppCardVariant.interactive:
        case AppCardVariant.emphasis:
          return AppShadows.cardShadows;
      }
    }

    final borderDecoration = BoxDecoration(
      borderRadius: effectiveRadius,
      border: getEffectiveBorder(),
      boxShadow: getEffectiveShadow(),
    );

    final innerPadding = Padding(
      padding: padding ?? const EdgeInsets.all(AppSpacing.cardPadding),
      child: child,
    );

    final cardBody = accentColor == null
        ? innerPadding
        : IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 4,
                  color: accentColor,
                ),
                Expanded(child: innerPadding),
              ],
            ),
          );

    return Container(
      decoration: borderDecoration,
      child: Material(
        color: getEffectiveBg(),
        borderRadius: effectiveRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          splashColor: AppColors.textPrimary.withValues(alpha: 0.05),
          highlightColor: AppColors.textPrimary.withValues(alpha: 0.06),
          child: cardBody,
        ),
      ),
    );
  }
}
