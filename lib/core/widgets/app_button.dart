import 'package:flutter/material.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_dimensions.dart';
import 'package:hrms_app/app/theme/app_radius.dart';

enum AppButtonVariant { primary, secondary, outline, text, danger }
enum AppButtonShape { rounded, pill }

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonShape shape;
  final bool isLoading;
  final IconData? icon;
  final double? width;
  final double height;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.shape = AppButtonShape.rounded,
    this.isLoading = false,
    this.icon,
    this.width,
    this.height = AppDimensions.buttonHeightPrimary,
  });

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null || isLoading;

    Color getBackgroundColor() {
      if (isDisabled) return AppColors.surfaceSubtle;
      switch (variant) {
        case AppButtonVariant.primary:
          return AppColors.primary; // Forest Primary CTA
        case AppButtonVariant.secondary:
          return AppColors.surfaceWhite;
        case AppButtonVariant.danger:
          return AppColors.error;
        case AppButtonVariant.outline:
        case AppButtonVariant.text:
          return Colors.transparent;
      }
    }

    Color getTextColor() {
      if (isDisabled) return AppColors.textMuted;
      switch (variant) {
        case AppButtonVariant.primary:
        case AppButtonVariant.danger:
          return Colors.white;
        case AppButtonVariant.secondary:
        case AppButtonVariant.outline:
        case AppButtonVariant.text:
          return AppColors.primary;
      }
    }

    final childWidget = isLoading
        ? SizedBox(
            height: 18,
            width: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(getTextColor()),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: getTextColor()),
                const SizedBox(width: 6),
              ],
              Text(
                text,
                style: TextStyle(
                  color: getTextColor(),
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          );

    final borderRadius = shape == AppButtonShape.pill ? AppRadius.borderPill : AppRadius.borderButton;

    BorderSide? getBorderSide() {
      if (variant == AppButtonVariant.secondary) {
        return const BorderSide(color: AppColors.primary, width: 1);
      }
      if (variant == AppButtonVariant.outline) {
        return const BorderSide(color: AppColors.borderLight, width: 1);
      }
      return null;
    }

    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: getBackgroundColor(),
          elevation: 0,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          minimumSize: Size(0, height),
          side: getBorderSide(),
          shape: RoundedRectangleBorder(
            borderRadius: borderRadius,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        onPressed: isDisabled ? null : onPressed,
        child: childWidget,
      ),
    );
  }
}
