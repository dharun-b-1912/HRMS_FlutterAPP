import '../models/payslip_model.dart';

abstract class PayrollRepository {
  Future<PayslipModel?> getCurrentPayroll();
  Future<List<PayslipModel>> getPayslips();
  Future<PayslipModel> getPayslipDetails(String id);
}
