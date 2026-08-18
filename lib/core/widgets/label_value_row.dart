import 'package:flutter/material.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';

class LabelValueRow extends StatelessWidget {
  final String label;
  final String value;
  final bool showDivider;
  final Widget? trailing;
  final bool isBold;

  const LabelValueRow({
    super.key,
    required this.label,
    required this.value,
    this.showDivider = true,
    this.trailing,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveWeight = isBold ? FontWeight.bold : FontWeight.w600;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  label,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: isBold ? AppColors.textPrimary : AppColors.textSecondary,
                    fontWeight: isBold ? FontWeight.bold : FontWeight.w400,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: trailing ??
                      Text(
                        value,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: effectiveWeight,
                          color: AppColors.textPrimary,
                        ),
                        textAlign: TextAlign.end,
                      ),
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          const Divider(height: 1, thickness: 0.5, color: AppColors.borderLight),
      ],
    );
  }
}
