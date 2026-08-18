import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';

class AppSectionHeader extends StatelessWidget {
  final String title;
  final String? actionTitle;
  final VoidCallback? onActionTap;
  final bool isEyebrow;

  const AppSectionHeader({
    super.key,
    required this.title,
    this.actionTitle,
    this.onActionTap,
    this.isEyebrow = false,
  });

  @override
  Widget build(BuildContext context) {
    final titleStyle = isEyebrow
        ? AppTextStyles.eyebrow
        : AppTextStyles.titleMedium;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: titleStyle),
        if (actionTitle != null)
          GestureDetector(
            onTap: onActionTap,
            child: Text(
              actionTitle!,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.accent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}
