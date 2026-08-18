import 'package:flutter/material.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/core/widgets/app_card.dart';

class StatStripItem {
  final String value;
  final String label;
  final Color? valueColor;

  const StatStripItem({
    required this.value,
    required this.label,
    this.valueColor,
  });
}

class StatStrip extends StatelessWidget {
  final StatStripItem item1;
  final StatStripItem item2;
  final StatStripItem item3;

  const StatStrip({
    super.key,
    required this.item1,
    required this.item2,
    required this.item3,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: AppSpacing.xs),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(child: _buildColumn(item1)),
            const VerticalDivider(width: 1, thickness: 0.5, color: AppColors.borderLight),
            Expanded(child: _buildColumn(item2)),
            const VerticalDivider(width: 1, thickness: 0.5, color: AppColors.borderLight),
            Expanded(child: _buildColumn(item3)),
          ],
        ),
      ),
    );
  }

  Widget _buildColumn(StatStripItem item) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          item.value,
          style: AppTextStyles.kpiNumber.copyWith(
            fontSize: 15,
            color: item.valueColor ?? AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          item.label,
          style: AppTextStyles.bodySmall.copyWith(fontSize: 11),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
