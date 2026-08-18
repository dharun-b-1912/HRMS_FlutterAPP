import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import '../../domain/models/request_category_model.dart';
import '../../domain/models/employee_request_model.dart';
import '../../domain/repositories/request_repository.dart';

class MockRequestRepository implements RequestRepository {
  final List<RequestCategoryModel> _categories = const [
    RequestCategoryModel(
      type: RequestType.attendanceRegularization,
      title: 'Attendance Regularization',
      description: 'Fix missed punch or incorrect timing',
      icon: Icons.access_time_filled_rounded,
      accentColor: AppColors.primary,
    ),
    RequestCategoryModel(
      type: RequestType.workFromHome,
      title: 'Work From Home',
      description: 'Request remote working days',
      icon: Icons.home_work_rounded,
      accentColor: AppColors.secondary,
    ),
    RequestCategoryModel(
      type: RequestType.hrGeneral,
      title: 'HR / General Request',
      description: 'General inquiry or policy clarification',
      icon: Icons.support_agent_rounded,
      accentColor: AppColors.info,
    ),
    RequestCategoryModel(
      type: RequestType.overtime,
      title: 'Overtime Claim',
      description: 'Submit extra working hours',
      icon: Icons.av_timer_rounded,
      accentColor: AppColors.warning,
    ),
    RequestCategoryModel(
      type: RequestType.expense,
      title: 'Expense Claim',
      description: 'Reimburse business travel & expenses',
      icon: Icons.payments_rounded,
      accentColor: AppColors.success,
    ),
    RequestCategoryModel(
      type: RequestType.travel,
      title: 'Travel Request',
      description: 'Request business trip approval',
      icon: Icons.flight_takeoff_rounded,
      accentColor: AppColors.secondary,
    ),
    RequestCategoryModel(
      type: RequestType.document,
      title: 'Document Request',
      description: 'Request experience or salary certificate',
      icon: Icons.article_rounded,
      accentColor: AppColors.primary,
    ),
  ];

  final List<EmployeeRequestModel> _requests = [
    EmployeeRequestModel(
      id: 'req_wfh_101',
      employeeName: 'Arun Kumar',
      requestType: RequestType.workFromHome,
      title: 'WFH for Client Sprint Delivery',
      description: 'Working remotely to handle late night deployment and client call.',
      status: RequestStatus.pending,
      startDate: DateTime.now().add(const Duration(days: 2)),
      endDate: DateTime.now().add(const Duration(days: 3)),
    ),
    EmployeeRequestModel(
      id: 'req_reg_100',
      employeeName: 'Arun Kumar',
      requestType: RequestType.attendanceRegularization,
      title: 'Missed Punch-In Correction',
      description: 'Biometric gate reader error at reception entrance.',
      status: RequestStatus.approved,
      startDate: DateTime.now().subtract(const Duration(days: 5)),
      endDate: DateTime.now().subtract(const Duration(days: 5)),
    ),
    EmployeeRequestModel(
      id: 'req_exp_099',
      employeeName: 'Arun Kumar',
      requestType: RequestType.expense,
      title: 'Client Lunch Expense',
      description: 'Team meeting lunch with external vendor stakeholders.',
      amount: 1450.0,
      status: RequestStatus.approved,
      startDate: DateTime.now().subtract(const Duration(days: 12)),
    ),
  ];

  @override
  Future<List<RequestCategoryModel>> getRequestCategories() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.from(_categories);
  }

  @override
  Future<List<EmployeeRequestModel>> getEmployeeRequests() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return List.from(_requests);
  }

  @override
  Future<EmployeeRequestModel> submitRequest(EmployeeRequestModel request) async {
    await Future.delayed(const Duration(milliseconds: 600));
    _requests.insert(0, request);
    return request;
  }

  @override
  Future<void> cancelRequest(String requestId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _requests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      final old = _requests[index];
      _requests[index] = old.copyWith(status: RequestStatus.cancelled);
    }
  }
}
