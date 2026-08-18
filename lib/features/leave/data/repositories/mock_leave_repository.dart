import 'dart:async';
import '../../domain/models/leave_type_model.dart';
import '../../domain/models/leave_balance_model.dart';
import '../../domain/models/leave_request_model.dart';
import '../../domain/repositories/leave_repository.dart';

class MockLeaveRepository implements LeaveRepository {
  final List<LeaveTypeModel> _leaveTypes = [
    const LeaveTypeModel(
      id: 'lt_casual',
      companyId: 'TEST-COMPANY-001',
      name: 'Casual Leave',
      code: 'CL',
      description: 'Used for short personal emergencies and commitments.',
      allowsHalfDay: true,
      requiresAttachment: false,
    ),
    const LeaveTypeModel(
      id: 'lt_sick',
      companyId: 'TEST-COMPANY-001',
      name: 'Sick Leave',
      code: 'SL',
      description: 'Used for medical illnesses and health recovery.',
      allowsHalfDay: true,
      requiresAttachment: true,
    ),
    const LeaveTypeModel(
      id: 'lt_earned',
      companyId: 'TEST-COMPANY-001',
      name: 'Earned Leave',
      code: 'EL',
      description: 'Annual accumulated vacation leave.',
      allowsHalfDay: false,
      requiresAttachment: false,
    ),
  ];

  final List<LeaveBalanceModel> _leaveBalances = [
    const LeaveBalanceModel(
      id: 'bal_1',
      companyId: 'TEST-COMPANY-001',
      employeeId: 'EMP001',
      leaveTypeId: 'lt_casual',
      leaveTypeName: 'Casual Leave',
      allocatedDays: 12.0,
      usedDays: 4.0,
      pendingDays: 2.0,
      availableDays: 6.0,
      year: 2026,
    ),
    const LeaveBalanceModel(
      id: 'bal_2',
      companyId: 'TEST-COMPANY-001',
      employeeId: 'EMP001',
      leaveTypeId: 'lt_sick',
      leaveTypeName: 'Sick Leave',
      allocatedDays: 10.0,
      usedDays: 1.5,
      pendingDays: 0.0,
      availableDays: 8.5,
      year: 2026,
    ),
    const LeaveBalanceModel(
      id: 'bal_3',
      companyId: 'TEST-COMPANY-001',
      employeeId: 'EMP001',
      leaveTypeId: 'lt_earned',
      leaveTypeName: 'Earned Leave',
      allocatedDays: 15.0,
      usedDays: 3.0,
      pendingDays: 0.0,
      availableDays: 12.0,
      year: 2026,
    ),
  ];

  final List<LeaveRequestModel> _leaveRequests = [
    LeaveRequestModel(
      id: 'req_101',
      employeeName: 'Arun Kumar',
      leaveTypeId: 'lt_casual',
      leaveType: 'Casual Leave',
      startDate: DateTime.now().add(const Duration(days: 4)),
      endDate: DateTime.now().add(const Duration(days: 5)),
      daysCount: 2.0,
      reason: 'Personal work in hometown and family event.',
      status: LeaveStatus.pending,
    ),
    LeaveRequestModel(
      id: 'req_100',
      employeeName: 'Arun Kumar',
      leaveTypeId: 'lt_earned',
      leaveType: 'Earned Leave',
      startDate: DateTime.now().subtract(const Duration(days: 18)),
      endDate: DateTime.now().subtract(const Duration(days: 15)),
      daysCount: 3.0,
      reason: 'Annual vacation trip.',
      status: LeaveStatus.approved,
    ),
    LeaveRequestModel(
      id: 'req_099',
      employeeName: 'Arun Kumar',
      leaveTypeId: 'lt_sick',
      leaveType: 'Sick Leave',
      startDate: DateTime.now().subtract(const Duration(days: 28)),
      endDate: DateTime.now().subtract(const Duration(days: 27)),
      daysCount: 1.5,
      reason: 'Fever and viral infection.',
      status: LeaveStatus.approved,
    ),
  ];

  @override
  Future<List<LeaveTypeModel>> getLeaveTypes() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.from(_leaveTypes);
  }

  @override
  Future<List<LeaveBalanceModel>> getLeaveBalances() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.from(_leaveBalances);
  }

  @override
  Future<List<LeaveRequestModel>> getLeaveRequests() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return List.from(_leaveRequests);
  }

  @override
  Future<LeaveRequestModel> applyLeave(LeaveRequestModel request) async {
    await Future.delayed(const Duration(milliseconds: 600));
    _leaveRequests.insert(0, request);
    return request;
  }

  @override
  Future<void> cancelLeave(String requestId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _leaveRequests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      final old = _leaveRequests[index];
      _leaveRequests[index] = old.copyWith(
        status: LeaveStatus.cancelled,
        cancelledAt: DateTime.now(),
      );
    }
  }
}
