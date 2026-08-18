import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_radius.dart';
import 'package:hrms_app/app/theme/app_shadows.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';

class TimeTrackerWidget extends StatelessWidget {
  final String title;
  final String timeString;
  final double progress; // 0.0 to 1.0 (elapsed shift fraction)
  final bool isRunning;
  final VoidCallback? onToggle;
  final VoidCallback? onStop;

  const TimeTrackerWidget({
    super.key,
    this.title = 'Shift Time Tracker',
    this.timeString = '07:45:12',
    this.progress = 0.85,
    this.isRunning = true,
    this.onToggle,
    this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    final pct = (progress.clamp(0.0, 1.0) * 100).toInt();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: AppRadius.borderCard,
        boxShadow: AppShadows.heroShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.primaryLight,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.statusGreen,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Content Row: Ring Progress Chart + Time & Action Controls
          Row(
            children: [
              // Radial Progress Ring using fl_chart
              SizedBox(
                width: 68,
                height: 68,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PieChart(
                      PieChartData(
                        sectionsSpace: 0,
                        centerSpaceRadius: 24,
                        startDegreeOffset: 270,
                        sections: [
                          PieChartSectionData(
                            color: AppColors.primaryLight,
                            value: pct.toDouble(),
                            radius: 6,
                            showTitle: false,
                          ),
                          PieChartSectionData(
                            color: Colors.white24,
                            value: (100 - pct).toDouble(),
                            radius: 6,
                            showTitle: false,
                          ),
                        ],
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$pct%',
                          style: AppTextStyles.tabularNumber.copyWith(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          'Shift',
                          style: TextStyle(color: AppColors.primaryLight, fontSize: 8),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),

              // Time Counter & Punch Controls
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      timeString,
                      style: AppTextStyles.tabularNumber.copyWith(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '08:52 AM Check-in • Standard 8h Shift',
                      style: TextStyle(color: AppColors.primaryLight, fontSize: 10),
                    ),
                  ],
                ),
              ),

              // Action Buttons
              Row(
                children: [
                  InkWell(
                    onTap: onToggle,
                    borderRadius: AppRadius.borderPill,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: onStop,
                    borderRadius: AppRadius.borderPill,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: AppColors.statusRed,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.stop_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
