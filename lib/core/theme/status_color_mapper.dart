import 'package:flutter/material.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/features/attendance/domain/models/attendance_record_model.dart';

enum LeaveType {
  casual,
  sick,
  earned,
}

Color colorForLeaveType(LeaveType type) => switch (type) {
      LeaveType.casual => AppColors.statusBlue,
      LeaveType.sick => AppColors.statusPink,
      LeaveType.earned => AppColors.accentMint,
    };

Color colorForLeaveTypeName(String leaveTypeName) {
  final lower = leaveTypeName.toLowerCase();
  if (lower.contains('sick')) {
    return colorForLeaveType(LeaveType.sick);
  } else if (lower.contains('earned') || lower.contains('privilege') || lower.contains('annual')) {
    return colorForLeaveType(LeaveType.earned);
  } else {
    return colorForLeaveType(LeaveType.casual);
  }
}

Color colorForAttendanceStatus(AttendanceStatus status) => switch (status) {
      AttendanceStatus.present => AppColors.statusGreen,
      AttendanceStatus.late => AppColors.statusOrange,
      AttendanceStatus.onLeave => AppColors.statusBlue,
      AttendanceStatus.absent => AppColors.statusRed,
      AttendanceStatus.halfDay => AppColors.statusOrange,
      AttendanceStatus.holiday => AppColors.info,
      AttendanceStatus.weeklyOff => AppColors.textSecondary,
    };

Color colorForTaskPriority(String priority) {
  final lower = priority.toLowerCase();
  if (lower.contains('high') || lower.contains('urgent')) {
    return AppColors.statusRed;
  } else if (lower.contains('medium') || lower.contains('in progress')) {
    return AppColors.statusOrange;
  } else {
    return AppColors.statusBlue;
  }
}
