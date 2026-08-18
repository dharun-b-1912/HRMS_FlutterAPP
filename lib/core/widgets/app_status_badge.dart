import 'package:flutter/material.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/core/theme/status_color_mapper.dart';
import 'package:hrms_app/features/attendance/domain/models/attendance_record_model.dart';
import 'package:hrms_app/features/leave/domain/models/leave_request_model.dart';
import 'package:hrms_app/features/manager/domain/models/team_member_model.dart';

class AppStatusBadge extends StatelessWidget {
  final String statusText;
  final Color bgColor;
  final Color textColor;
  final Color? dotColor;

  const AppStatusBadge({
    super.key,
    required this.statusText,
    required this.bgColor,
    required this.textColor,
    this.dotColor,
  });

  factory AppStatusBadge.attendance(AttendanceStatus status, {bool isLight = false}) {
    if (isLight) {
      String text;
      switch (status) {
        case AttendanceStatus.present: text = 'Present'; break;
        case AttendanceStatus.absent: text = 'Absent'; break;
        case AttendanceStatus.onLeave: text = 'On Leave'; break;
        case AttendanceStatus.late: text = 'Late'; break;
        case AttendanceStatus.halfDay: text = 'Half Day'; break;
        case AttendanceStatus.holiday: text = 'Holiday'; break;
        case AttendanceStatus.weeklyOff: text = 'Weekly Off'; break;
      }
      return AppStatusBadge(
        statusText: text,
        bgColor: Colors.white.withValues(alpha: 0.15),
        textColor: Colors.white,
        dotColor: colorForAttendanceStatus(status),
      );
    }

    switch (status) {
      case AttendanceStatus.present:
        return const AppStatusBadge(
          statusText: 'Present',
          bgColor: AppColors.successBg,
          textColor: AppColors.statusGreen,
        );
      case AttendanceStatus.absent:
        return const AppStatusBadge(
          statusText: 'Absent',
          bgColor: AppColors.errorBg,
          textColor: AppColors.statusRed,
        );
      case AttendanceStatus.onLeave:
        return const AppStatusBadge(
          statusText: 'On Leave',
          bgColor: AppColors.infoBg,
          textColor: AppColors.statusBlue,
        );
      case AttendanceStatus.late:
        return const AppStatusBadge(
          statusText: 'Late',
          bgColor: AppColors.warningBg,
          textColor: AppColors.statusOrange,
        );
      case AttendanceStatus.halfDay:
        return const AppStatusBadge(
          statusText: 'Half Day',
          bgColor: AppColors.warningBg,
          textColor: AppColors.statusOrange,
        );
      case AttendanceStatus.holiday:
        return const AppStatusBadge(
          statusText: 'Holiday',
          bgColor: AppColors.infoBg,
          textColor: AppColors.statusBlue,
        );
      case AttendanceStatus.weeklyOff:
        return const AppStatusBadge(
          statusText: 'Weekly Off',
          bgColor: AppColors.scaffoldBg,
          textColor: AppColors.textSecondary,
        );
    }
  }

  factory AppStatusBadge.leave(LeaveStatus status) {
    switch (status) {
      case LeaveStatus.pending:
        return const AppStatusBadge(
          statusText: 'Pending',
          bgColor: AppColors.warningBg,
          textColor: AppColors.statusOrange,
        );
      case LeaveStatus.approved:
        return const AppStatusBadge(
          statusText: 'Approved',
          bgColor: AppColors.successBg,
          textColor: AppColors.statusGreen,
        );
      case LeaveStatus.rejected:
        return const AppStatusBadge(
          statusText: 'Rejected',
          bgColor: AppColors.errorBg,
          textColor: AppColors.statusRed,
        );
      case LeaveStatus.cancelled:
        return const AppStatusBadge(
          statusText: 'Cancelled',
          bgColor: AppColors.scaffoldBg,
          textColor: AppColors.textSecondary,
        );
    }
  }

  factory AppStatusBadge.employment(EmploymentStatus status) {
    switch (status) {
      case EmploymentStatus.active:
        return const AppStatusBadge(
          statusText: 'Active',
          bgColor: AppColors.successBg,
          textColor: AppColors.statusGreen,
        );
      case EmploymentStatus.probation:
        return const AppStatusBadge(
          statusText: 'Probation',
          bgColor: AppColors.warningBg,
          textColor: AppColors.statusOrange,
        );
      case EmploymentStatus.noticePeriod:
        return const AppStatusBadge(
          statusText: 'Notice Period',
          bgColor: AppColors.errorBg,
          textColor: AppColors.statusPink,
        );
      case EmploymentStatus.onLeave:
        return const AppStatusBadge(
          statusText: 'On Leave',
          bgColor: AppColors.infoBg,
          textColor: AppColors.statusBlue,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveDotColor = dotColor ?? textColor;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: effectiveDotColor.withValues(alpha: 0.2), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: effectiveDotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            statusText,
            style: TextStyle(
              color: textColor,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
