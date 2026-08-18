import 'package:flutter/material.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_radius.dart';

class AppSegmentedToggle extends StatelessWidget {
  final String firstOption;
  final String secondOption;
  final bool isSecondSelected;
  final ValueChanged<bool> onChanged;

  const AppSegmentedToggle({
    super.key,
    required this.firstOption,
    required this.secondOption,
    required this.isSecondSelected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: AppColors.borderLight,
        borderRadius: AppRadius.borderToggleSegment,
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              key: const Key('segmented_toggle_option_1'),
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(false),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                decoration: BoxDecoration(
                  color: !isSecondSelected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.toggleSegment - 2),
                ),
                alignment: Alignment.center,
                child: Text(
                  firstOption,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: !isSecondSelected ? Colors.white : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              key: const Key('segmented_toggle_option_2'),
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(true),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                decoration: BoxDecoration(
                  color: isSecondSelected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.toggleSegment - 2),
                ),
                alignment: Alignment.center,
                child: Text(
                  secondOption,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isSecondSelected ? Colors.white : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
