import 'package:hrms_app/features/attendance/domain/models/attendance_record_model.dart';
import 'package:hrms_app/features/leave/domain/models/leave_request_model.dart';
import 'package:hrms_app/features/notifications/domain/models/notification_model.dart';
import 'package:hrms_app/features/manager/domain/models/team_member_model.dart';

class EmployeeDashboardData {
  final AttendanceRecordModel todayAttendance;
  final double availableLeaves;
  final double usedLeaves;
  final int pendingLeaveRequests;
  final List<AttendanceRecordModel> recentAttendance;
  final List<NotificationModel> recentNotifications;

  const EmployeeDashboardData({
    required this.todayAttendance,
    required this.availableLeaves,
    required this.usedLeaves,
    required this.pendingLeaveRequests,
    required this.recentAttendance,
    required this.recentNotifications,
  });
}

class ManagerDashboardData {
  final int totalTeamMembers;
  final int presentCount;
  final int absentCount;
  final int onLeaveCount;
  final int lateCount;
  final List<LeaveRequestModel> pendingApprovals;
  final List<TeamMemberModel> teamMembers;

  const ManagerDashboardData({
    required this.totalTeamMembers,
    required this.presentCount,
    required this.absentCount,
    required this.onLeaveCount,
    required this.lateCount,
    required this.pendingApprovals,
    required this.teamMembers,
  });
}

abstract class DashboardRepository {
  Future<EmployeeDashboardData> getEmployeeDashboardData();
  Future<ManagerDashboardData> getManagerDashboardData();
  Future<AttendanceRecordModel> checkIn();
  Future<AttendanceRecordModel> checkOut();
}
