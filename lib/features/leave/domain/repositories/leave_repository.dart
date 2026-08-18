import '../models/leave_type_model.dart';
import '../models/leave_balance_model.dart';
import '../models/leave_request_model.dart';

abstract class LeaveRepository {
  Future<List<LeaveTypeModel>> getLeaveTypes();
  Future<List<LeaveBalanceModel>> getLeaveBalances();
  Future<List<LeaveRequestModel>> getLeaveRequests();
  Future<LeaveRequestModel> applyLeave(LeaveRequestModel request);
  Future<void> cancelLeave(String requestId);
}
