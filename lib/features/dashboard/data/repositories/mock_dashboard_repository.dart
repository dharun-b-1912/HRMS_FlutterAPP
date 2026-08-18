import 'dart:async';
import 'package:hrms_app/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:hrms_app/features/attendance/domain/models/attendance_record_model.dart';
import 'package:hrms_app/features/leave/domain/models/leave_request_model.dart';
import 'package:hrms_app/features/notifications/domain/models/notification_model.dart';
import 'package:hrms_app/features/manager/domain/models/team_member_model.dart';

// TODO: SupabaseDashboardRepository not yet implemented
class MockDashboardRepository implements DashboardRepository {
  AttendanceRecordModel _todayRecord = AttendanceRecordModel(
    id: 'att_today',
    date: DateTime.now(),
    checkInTime: null,
    checkOutTime: null,
    workingHours: '0h 0m',
    status: AttendanceStatus.absent,
  );

  @override
  Future<EmployeeDashboardData> getEmployeeDashboardData() async {
    await Future.delayed(const Duration(milliseconds: 600));

    final recentAttendance = [
      AttendanceRecordModel(
        id: 'att_1',
        date: DateTime.now().subtract(const Duration(days: 1)),
        checkInTime: '09:04 AM',
        checkOutTime: '06:12 PM',
        workingHours: '9h 08m',
        status: AttendanceStatus.present,
      ),
      AttendanceRecordModel(
        id: 'att_2',
        date: DateTime.now().subtract(const Duration(days: 2)),
        checkInTime: '09:30 AM',
        checkOutTime: '06:05 PM',
        workingHours: '8h 35m',
        status: AttendanceStatus.late,
      ),
      AttendanceRecordModel(
        id: 'att_3',
        date: DateTime.now().subtract(const Duration(days: 3)),
        checkInTime: '09:00 AM',
        checkOutTime: '06:00 PM',
        workingHours: '9h 00m',
        status: AttendanceStatus.present,
      ),
    ];

    final recentNotifications = [
      NotificationModel(
        id: 'notif_1',
        type: 'HR',
        title: 'Company Announcement',
        message: 'Quarterly Townhall meeting scheduled for Friday at 3:00 PM IST.',
        sourceModule: 'HR',
        isRead: false,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      NotificationModel(
        id: 'notif_2',
        type: 'Payroll',
        title: 'Payslip Released',
        message: 'Your payslip for July 2026 is now available for download.',
        sourceModule: 'Payroll',
        isRead: true,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];

    return EmployeeDashboardData(
      todayAttendance: _todayRecord,
      availableLeaves: 14.5,
      usedLeaves: 5.5,
      pendingLeaveRequests: 1,
      recentAttendance: recentAttendance,
      recentNotifications: recentNotifications,
    );
  }

  @override
  Future<ManagerDashboardData> getManagerDashboardData() async {
    await Future.delayed(const Duration(milliseconds: 600));

    final pendingApprovals = [
      LeaveRequestModel(
        id: 'lvr_101',
        employeeName: 'Rahul Verma',
        leaveType: 'Casual Leave',
        startDate: DateTime.now().add(const Duration(days: 2)),
        endDate: DateTime.now().add(const Duration(days: 3)),
        daysCount: 2.0,
        reason: 'Family event in hometown',
        status: LeaveStatus.pending,
      ),
      LeaveRequestModel(
        id: 'lvr_102',
        employeeName: 'Sneha Patel',
        leaveType: 'Sick Leave',
        startDate: DateTime.now().add(const Duration(days: 5)),
        endDate: DateTime.now().add(const Duration(days: 5)),
        daysCount: 1.0,
        reason: 'Medical checkup',
        status: LeaveStatus.pending,
      ),
    ];

    final teamMembers = [
      TeamMemberModel(
        id: 'tm_1',
        name: 'Rahul Verma',
        employeeId: 'JCS-EMP-208',
        role: 'Frontend Developer',
        department: 'Engineering',
        todayStatus: AttendanceStatus.present,
        employmentStatus: EmploymentStatus.active,
        checkInTime: '09:02 AM',
        joiningDate: DateTime(2023, 3, 15),
        email: 'rahul.v@company.com',
        phone: '+91 98765 43210',
      ),
      TeamMemberModel(
        id: 'tm_2',
        name: 'Sneha Patel',
        employeeId: 'JCS-EMP-212',
        role: 'UI/UX Designer',
        department: 'Design',
        todayStatus: AttendanceStatus.present,
        employmentStatus: EmploymentStatus.probation,
        checkInTime: '09:15 AM',
        joiningDate: DateTime(2026, 5, 10),
        email: 'sneha.p@company.com',
        phone: '+91 98765 43211',
      ),
      TeamMemberModel(
        id: 'tm_3',
        name: 'Vikram Singh',
        employeeId: 'JCS-EMP-215',
        role: 'Backend Engineer',
        department: 'Engineering',
        todayStatus: AttendanceStatus.onLeave,
        employmentStatus: EmploymentStatus.onLeave,
        checkInTime: '--:--',
        joiningDate: DateTime(2024, 1, 10),
        email: 'vikram.s@company.com',
        phone: '+91 98765 43212',
      ),
      TeamMemberModel(
        id: 'tm_4',
        name: 'Ananya Roy',
        employeeId: 'JCS-EMP-220',
        role: 'QA Lead',
        department: 'QA',
        todayStatus: AttendanceStatus.late,
        employmentStatus: EmploymentStatus.active,
        checkInTime: '10:05 AM',
        joiningDate: DateTime(2021, 11, 20),
        email: 'ananya.r@company.com',
        phone: '+91 98765 43213',
      ),
      TeamMemberModel(
        id: 'tm_5',
        name: 'Arjun Nair',
        employeeId: 'JCS-EMP-225',
        role: 'Senior System Architect',
        department: 'Engineering',
        todayStatus: AttendanceStatus.present,
        employmentStatus: EmploymentStatus.noticePeriod,
        checkInTime: '08:45 AM',
        joiningDate: DateTime(2020, 6, 1),
        email: 'arjun.n@company.com',
        phone: '+91 98765 43214',
      ),
      TeamMemberModel(
        id: 'tm_6',
        name: 'Priya Sharma',
        employeeId: 'JCS-EMP-230',
        role: 'Product Specialist',
        department: 'Product',
        todayStatus: AttendanceStatus.present,
        employmentStatus: EmploymentStatus.active,
        checkInTime: '09:10 AM',
        joiningDate: DateTime(2025, 2, 14),
        email: 'priya.s@company.com',
        phone: '+91 98765 43215',
      ),
      TeamMemberModel(
        id: 'tm_7',
        name: 'Karthi M.',
        employeeId: 'JCS-EMP-240',
        role: 'DevOps Engineer',
        department: 'Engineering',
        todayStatus: AttendanceStatus.present,
        employmentStatus: EmploymentStatus.probation,
        checkInTime: '09:00 AM',
        joiningDate: DateTime(2026, 4, 1),
        email: 'karthi.m@company.com',
        phone: '+91 98765 43216',
      ),
      TeamMemberModel(
        id: 'tm_8',
        name: 'Deepa Subramanian',
        employeeId: 'JCS-EMP-245',
        role: 'Lead Mobile Architect',
        department: 'Engineering',
        todayStatus: AttendanceStatus.present,
        employmentStatus: EmploymentStatus.active,
        checkInTime: '08:50 AM',
        joiningDate: DateTime(2019, 9, 15),
        email: 'deepa.s@company.com',
        phone: '+91 98765 43217',
      ),
    ];

    return ManagerDashboardData(
      totalTeamMembers: teamMembers.length,
      presentCount: 6,
      absentCount: 0,
      onLeaveCount: 1,
      lateCount: 1,
      pendingApprovals: pendingApprovals,
      teamMembers: teamMembers,
    );
  }

  @override
  Future<AttendanceRecordModel> checkIn() async {
    await Future.delayed(const Duration(milliseconds: 500));
    final now = DateTime.now();
    final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} AM';
    _todayRecord = AttendanceRecordModel(
      id: 'att_today',
      date: now,
      checkInTime: timeStr,
      checkOutTime: null,
      workingHours: 'In progress',
      status: AttendanceStatus.present,
    );
    return _todayRecord;
  }

  @override
  Future<AttendanceRecordModel> checkOut() async {
    await Future.delayed(const Duration(milliseconds: 500));
    final now = DateTime.now();
    final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} PM';
    _todayRecord = AttendanceRecordModel(
      id: 'att_today',
      date: now,
      checkInTime: _todayRecord.checkInTime ?? '09:00 AM',
      checkOutTime: timeStr,
      workingHours: '8h 30m',
      status: AttendanceStatus.present,
    );
    return _todayRecord;
  }
}
