import 'package:dio/dio.dart';
import 'package:hrms_app/app/config/app_config.dart';
import '../../domain/models/payslip_model.dart';
import '../../domain/repositories/payroll_repository.dart';
import 'mock_payroll_repository.dart';

class SupabasePayrollRepository implements PayrollRepository {
  final Dio _dio;
  final MockPayrollRepository _mockFallback;

  SupabasePayrollRepository([Dio? dio])
      : _dio = dio ?? Dio(),
        _mockFallback = MockPayrollRepository();

  String get _baseUrl => '${AppConfig.current.apiBaseUrl}/rest/v1';

  @override
  Future<PayslipModel?> getCurrentPayroll() async {
    if (AppConfig.current.enableMockData) {
      return await _mockFallback.getCurrentPayroll();
    }
    try {
      final list = await getPayslips();
      return list.isNotEmpty ? list.first : null;
    } catch (_) {
      if (AppConfig.current.enableMockData) {
        return await _mockFallback.getCurrentPayroll();
      }
      rethrow;
    }
  }

  @override
  Future<List<PayslipModel>> getPayslips() async {
    if (AppConfig.current.enableMockData) {
      return await _mockFallback.getPayslips();
    }
    try {
      final response = await _dio.get('$_baseUrl/payslips?select=*,payslip_earnings(*),payslip_deductions(*)&order=pay_date.desc');
      final list = response.data as List<dynamic>;
      final payslips = list.map((json) => PayslipModel.fromJson(json as Map<String, dynamic>)).toList();
      return payslips.isEmpty && AppConfig.current.enableMockData ? await _mockFallback.getPayslips() : payslips;
    } catch (e) {
      if (AppConfig.current.enableMockData) {
        return await _mockFallback.getPayslips();
      }
      rethrow;
    }
  }

  @override
  Future<PayslipModel> getPayslipDetails(String id) async {
    if (AppConfig.current.enableMockData) {
      return await _mockFallback.getPayslipDetails(id);
    }
    try {
      final response = await _dio.get('$_baseUrl/payslips?id=eq.$id&select=*,payslip_earnings(*),payslip_deductions(*)');
      final list = response.data as List<dynamic>;
      if (list.isNotEmpty) {
        return PayslipModel.fromJson(list.first as Map<String, dynamic>);
      }
      if (AppConfig.current.enableMockData) {
        return await _mockFallback.getPayslipDetails(id);
      }
      throw Exception('Payslip not found');
    } catch (e) {
      if (AppConfig.current.enableMockData) {
        return await _mockFallback.getPayslipDetails(id);
      }
      rethrow;
    }
  }
}
