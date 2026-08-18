import 'package:flutter/material.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/core/widgets/app_card.dart';

class SegmentedProgressCard extends StatelessWidget {
  final double casualDays;
  final double sickDays;
  final double earnedDays;
  final VoidCallback? onTap;

  const SegmentedProgressCard({
    super.key,
    this.casualDays = 6.0,
    this.sickDays = 8.5,
    this.earnedDays = 12.0,
    this.onTap,
  });

  double get _total => casualDays + sickDays + earnedDays;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Leave Balance Breakdown',
                style: AppTextStyles.cardTitle,
              ),
              Text(
                '${_total.toStringAsFixed(1)} Days Total',
                style: AppTextStyles.labelLarge.copyWith(color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // 3-Segment Horizontal Stacked Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 10,
              child: Row(
                children: [
                  Expanded(
                    flex: (casualDays * 10).toInt(),
                    child: Container(color: AppColors.statusBlue),
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    flex: (sickDays * 10).toInt(),
                    child: Container(color: AppColors.statusPink),
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    flex: (earnedDays * 10).toInt(),
                    child: Container(color: AppColors.statusGreen),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Legend Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _LegendItem(color: AppColors.statusBlue, label: 'Casual', days: '${casualDays}d'),
              _LegendItem(color: AppColors.statusPink, label: 'Sick', days: '${sickDays}d'),
              _LegendItem(color: AppColors.statusGreen, label: 'Earned', days: '${earnedDays}d'),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final String days;

  const _LegendItem({required this.color, required this.label, required this.days});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: AppTextStyles.bodySmall),
        const SizedBox(width: 4),
        Text(days, style: AppTextStyles.labelLarge),
      ],
    );
  }
}
