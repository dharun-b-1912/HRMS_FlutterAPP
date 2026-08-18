import 'package:flutter/material.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_radius.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/core/theme/status_color_mapper.dart';
import 'package:hrms_app/features/attendance/domain/models/attendance_record_model.dart';

class WeekAttendanceStrip extends StatelessWidget {
  final VoidCallback? onTap;

  const WeekAttendanceStrip({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    final days = const [
      {'day': 'M', 'date': '11', 'status': AttendanceStatus.present, 'isToday': false},
      {'day': 'T', 'date': '12', 'status': AttendanceStatus.present, 'isToday': false},
      {'day': 'W', 'date': '13', 'status': AttendanceStatus.present, 'isToday': false},
      {'day': 'T', 'date': '14', 'status': AttendanceStatus.late, 'isToday': false},
      {'day': 'F', 'date': '15', 'status': AttendanceStatus.present, 'isToday': true},
      {'day': 'S', 'date': '16', 'status': AttendanceStatus.weeklyOff, 'isToday': false},
      {'day': 'S', 'date': '17', 'status': AttendanceStatus.weeklyOff, 'isToday': false},
    ];

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.borderPill,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: days.map((d) {
            final status = d['status'] as AttendanceStatus;
            final isToday = d['isToday'] as bool;
            final isWeekendOrOff = status == AttendanceStatus.weeklyOff || status == AttendanceStatus.holiday;

            final cellFillColor = isWeekendOrOff
                ? AppColors.surfaceWhite
                : colorForAttendanceStatus(status);

            final textColor = isWeekendOrOff ? AppColors.textSecondary : Colors.white;

            return Container(
              width: 42,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: cellFillColor,
                borderRadius: AppRadius.borderPill,
                border: Border.all(
                  color: isToday
                      ? AppColors.primary
                      : (isWeekendOrOff ? AppColors.borderLight : cellFillColor),
                  width: isToday ? 2.0 : 1.0,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    d['day'] as String,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    d['date'] as String,
                    style: AppTextStyles.tabularNumber.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
