import 'payroll_component_model.dart';

class PayslipModel {
  final String id;
  final String companyId;
  final String employeeId;
  final String employeeName;
  final String payrollPeriod;
  final DateTime payDate;
  final double grossSalary;
  final double totalEarnings;
  final double totalDeductions;
  final double netSalary;
  final String currency;
  final String status;
  final String? documentPath;
  final List<PayrollComponentModel> earnings;
  final List<PayrollComponentModel> deductions;

  const PayslipModel({
    required this.id,
    this.companyId = 'TEST-COMPANY-001',
    this.employeeId = 'EMP001',
    this.employeeName = 'Arun Kumar',
    required this.payrollPeriod,
    required this.payDate,
    required this.grossSalary,
    required this.totalEarnings,
    required this.totalDeductions,
    required this.netSalary,
    this.currency = 'INR',
    this.status = 'PUBLISHED',
    this.documentPath,
    this.earnings = const [],
    this.deductions = const [],
  });

  static String formatAmount(double amount) {
    final intVal = amount.toInt();
    final str = intVal.toString();
    if (str.length <= 3) return '₹$str';
    
    final lastThree = str.substring(str.length - 3);
    final otherNumbers = str.substring(0, str.length - 3);
    final formattedOther = otherNumbers.replaceAllMapped(
      RegExp(r'(\d+?)(?=(\d{2})+$)'),
      (Match m) => '${m[1]},',
    );
    return '₹$formattedOther,$lastThree';
  }

  String get formattedNetSalary => formatAmount(netSalary);
  String get formattedGrossSalary => formatAmount(grossSalary);
  String get formattedTotalDeductions => formatAmount(totalDeductions);

  factory PayslipModel.fromJson(Map<String, dynamic> json) {
    final earningsJson = json['payslip_earnings'] as List<dynamic>? ?? [];
    final deductionsJson = json['payslip_deductions'] as List<dynamic>? ?? [];

    return PayslipModel(
      id: json['id'] as String,
      companyId: json['company_id'] as String? ?? '',
      employeeId: json['employee_id'] as String? ?? '',
      employeeName: json['employee_name'] as String? ?? 'Arun Kumar',
      payrollPeriod: json['payroll_period'] as String? ?? 'August 2026',
      payDate: DateTime.parse(json['pay_date'] as String),
      grossSalary: (json['gross_salary'] as num?)?.toDouble() ?? 0.0,
      totalEarnings: (json['total_earnings'] as num?)?.toDouble() ?? 0.0,
      totalDeductions: (json['total_deductions'] as num?)?.toDouble() ?? 0.0,
      netSalary: (json['net_salary'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'INR',
      status: json['status'] as String? ?? 'PUBLISHED',
      documentPath: json['document_path'] as String?,
      earnings: earningsJson.map((e) => PayrollComponentModel.fromJson(e as Map<String, dynamic>)).toList(),
      deductions: deductionsJson.map((d) => PayrollComponentModel.fromJson(d as Map<String, dynamic>)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'company_id': companyId,
      'employee_id': employeeId,
      'payroll_period': payrollPeriod,
      'pay_date': payDate.toIso8601String().split('T')[0],
      'gross_salary': grossSalary,
      'total_earnings': totalEarnings,
      'total_deductions': totalDeductions,
      'net_salary': netSalary,
      'currency': currency,
      'status': status,
      'document_path': documentPath,
    };
  }
}
