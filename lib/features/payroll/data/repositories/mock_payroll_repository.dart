import 'dart:async';
import '../../domain/models/payroll_component_model.dart';
import '../../domain/models/payslip_model.dart';
import '../../domain/repositories/payroll_repository.dart';

class MockPayrollRepository implements PayrollRepository {
  final List<PayslipModel> _payslips = [
    PayslipModel(
      id: 'ps_aug_2026',
      payrollPeriod: 'August 2026',
      payDate: DateTime(2026, 8, 31),
      grossSalary: 52000.0,
      totalEarnings: 52000.0,
      totalDeductions: 7000.0,
      netSalary: 45000.0,
      documentPath: 'payslips/2026_august_payslip.pdf',
      earnings: const [
        PayrollComponentModel(id: 'e1', componentName: 'Basic Salary', amount: 32000.0),
        PayrollComponentModel(id: 'e2', componentName: 'House Rent Allowance (HRA)', amount: 12000.0),
        PayrollComponentModel(id: 'e3', componentName: 'Special Allowance', amount: 5000.0),
        PayrollComponentModel(id: 'e4', componentName: 'Conveyance Allowance', amount: 3000.0),
      ],
      deductions: const [
        PayrollComponentModel(id: 'd1', componentName: 'Provident Fund (PF)', amount: 3600.0),
        PayrollComponentModel(id: 'd2', componentName: 'Income Tax (TDS)', amount: 3200.0),
        PayrollComponentModel(id: 'd3', componentName: 'Professional Tax (PT)', amount: 200.0),
      ],
    ),
    PayslipModel(
      id: 'ps_jul_2026',
      payrollPeriod: 'July 2026',
      payDate: DateTime(2026, 7, 31),
      grossSalary: 52000.0,
      totalEarnings: 52000.0,
      totalDeductions: 7000.0,
      netSalary: 45000.0,
      documentPath: 'payslips/2026_july_payslip.pdf',
      earnings: const [
        PayrollComponentModel(id: 'e1', componentName: 'Basic Salary', amount: 32000.0),
        PayrollComponentModel(id: 'e2', componentName: 'House Rent Allowance (HRA)', amount: 12000.0),
        PayrollComponentModel(id: 'e3', componentName: 'Special Allowance', amount: 5000.0),
        PayrollComponentModel(id: 'e4', componentName: 'Conveyance Allowance', amount: 3000.0),
      ],
      deductions: const [
        PayrollComponentModel(id: 'd1', componentName: 'Provident Fund (PF)', amount: 3600.0),
        PayrollComponentModel(id: 'd2', componentName: 'Income Tax (TDS)', amount: 3200.0),
        PayrollComponentModel(id: 'd3', componentName: 'Professional Tax (PT)', amount: 200.0),
      ],
    ),
    PayslipModel(
      id: 'ps_jun_2026',
      payrollPeriod: 'June 2026',
      payDate: DateTime(2026, 6, 30),
      grossSalary: 50000.0,
      totalEarnings: 50000.0,
      totalDeductions: 6000.0,
      netSalary: 44000.0,
      documentPath: 'payslips/2026_june_payslip.pdf',
      earnings: const [
        PayrollComponentModel(id: 'e1', componentName: 'Basic Salary', amount: 30000.0),
        PayrollComponentModel(id: 'e2', componentName: 'House Rent Allowance (HRA)', amount: 12000.0),
        PayrollComponentModel(id: 'e3', componentName: 'Special Allowance', amount: 5000.0),
        PayrollComponentModel(id: 'e4', componentName: 'Conveyance Allowance', amount: 3000.0),
      ],
      deductions: const [
        PayrollComponentModel(id: 'd1', componentName: 'Provident Fund (PF)', amount: 3600.0),
        PayrollComponentModel(id: 'd2', componentName: 'Income Tax (TDS)', amount: 2200.0),
        PayrollComponentModel(id: 'd3', componentName: 'Professional Tax (PT)', amount: 200.0),
      ],
    ),
  ];

  @override
  Future<PayslipModel?> getCurrentPayroll() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _payslips.first;
  }

  @override
  Future<List<PayslipModel>> getPayslips() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return List.from(_payslips);
  }

  @override
  Future<PayslipModel> getPayslipDetails(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _payslips.firstWhere(
      (p) => p.id == id,
      orElse: () => _payslips.first,
    );
  }
}
