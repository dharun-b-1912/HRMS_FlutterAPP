import 'package:flutter/material.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_dimensions.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/core/widgets/app_button.dart';

class AppPrimaryAction extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool isPinnedBottom;

  const AppPrimaryAction({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isPinnedBottom = false,
  });

  @override
  Widget build(BuildContext context) {
    final buttonWidget = AppButton(
      text: label,
      onPressed: onPressed,
      icon: icon,
      isLoading: isLoading,
      variant: AppButtonVariant.primary,
      height: AppDimensions.buttonHeightPrimary,
    );

    if (!isPinnedBottom) return buttonWidget;

    return Container(
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        top: AppSpacing.sm,
        bottom: MediaQuery.of(context).padding.bottom + AppSpacing.sm,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceWhite,
        border: Border(top: BorderSide(color: AppColors.borderLight, width: 1)),
      ),
      child: buttonWidget,
    );
  }
}
