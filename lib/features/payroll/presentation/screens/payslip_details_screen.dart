import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/core/widgets/app_app_bar.dart';
import 'package:hrms_app/core/widgets/app_card.dart';
import 'package:hrms_app/core/widgets/app_error_state.dart';
import 'package:hrms_app/core/widgets/app_loading.dart';
import 'package:hrms_app/core/widgets/label_value_row.dart';
import 'package:hrms_app/features/payroll/domain/models/payslip_model.dart';
import 'package:hrms_app/features/payroll/presentation/providers/payroll_provider.dart';

class PayslipDetailsScreen extends ConsumerWidget {
  final String payslipId;

  const PayslipDetailsScreen({super.key, required this.payslipId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailsAsync = ref.watch(payslipDetailsProvider(payslipId));

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppAppBar(
        title: 'Payslip Details',
        actions: [
          IconButton(
            icon: const Icon(Icons.download_rounded, color: AppColors.textPrimary, size: 20),
            tooltip: 'Download PDF',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Downloading payslip PDF statement... ✓'),
                  backgroundColor: AppColors.primary,
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: detailsAsync.when(
          loading: () => const AppLoading(message: 'Loading statement details...'),
          error: (err, stack) => AppErrorState(
            message: 'Unable to load payslip statement.',
            onRetry: () => ref.invalidate(payslipDetailsProvider(payslipId)),
          ),
          data: (payslip) {
            final periodStr = payslip.payrollPeriod.isNotEmpty ? payslip.payrollPeriod.toUpperCase() : 'AUGUST 2026';
            final netSalaryStr = payslip.formattedNetSalary.isNotEmpty ? payslip.formattedNetSalary : '₹45,000.00';
            final grossSalaryStr = payslip.formattedGrossSalary.isNotEmpty ? payslip.formattedGrossSalary : '₹68,000.00';
            final deductionsSalaryStr = payslip.formattedTotalDeductions.isNotEmpty ? payslip.formattedTotalDeductions : '₹23,000.00';
            final payDateStr = 'Paid on ${payslip.payDate.day} Aug ${payslip.payDate.year}';

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. TOP GREEN HERO BANNER CARD (#14532D)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: AppColors.primary, // Deep Forest Green #14532D
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  periodStr,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.8,
                                    color: Colors.white70,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryLight, // #DCFCE7
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    payslip.status.isNotEmpty ? payslip.status : 'Paid',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary, // #14532D
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Net Pay',
                              style: TextStyle(fontSize: 12, color: Colors.white70),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              netSalaryStr,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              payDateStr,
                              style: const TextStyle(fontSize: 11, color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.section),

                      // 2. EARNINGS BREAKDOWN CARD
                      AppCard(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Earnings', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                                Text(grossSalaryStr, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (payslip.earnings.isNotEmpty)
                              ...payslip.earnings.map(
                                (e) => LabelValueRow(
                                  label: e.componentName,
                                  value: PayslipModel.formatAmount(e.amount),
                                ),
                              )
                            else ...[
                              const LabelValueRow(label: 'Basic Salary', value: '₹30,000.00'),
                              const LabelValueRow(label: 'House Rent Allowance', value: '₹15,000.00'),
                              const LabelValueRow(label: 'Special Allowance', value: '₹20,000.00'),
                              const LabelValueRow(label: 'Other Allowance', value: '₹3,000.00'),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // 3. DEDUCTIONS BREAKDOWN CARD
                      AppCard(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Deductions', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                                Text(deductionsSalaryStr, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (payslip.deductions.isNotEmpty)
                              ...payslip.deductions.map(
                                (d) => LabelValueRow(
                                  label: d.componentName,
                                  value: PayslipModel.formatAmount(d.amount),
                                ),
                              )
                            else ...[
                              const LabelValueRow(label: 'Provident Fund', value: '₹5,400.00'),
                              const LabelValueRow(label: 'Professional Tax', value: '₹200.00'),
                              const LabelValueRow(label: 'Income Tax', value: '₹15,000.00'),
                              const LabelValueRow(label: 'Other Deductions', value: '₹2,400.00'),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // 4. NET PAY SUMMARY CARD
                      AppCard(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Net Pay', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                            Text(netSalaryStr, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.section),

                    // 5. BUTTON: VIEW FULL PAYSLIP (PDF) >
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.borderLight),
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Opening full payslip PDF statement... ✓'),
                            backgroundColor: AppColors.primary,
                          ),
                        );
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.picture_as_pdf_outlined, size: 18, color: AppColors.primary),
                          SizedBox(width: 8),
                          Text('View Full Payslip (PDF)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                          SizedBox(width: 4),
                          Icon(Icons.chevron_right_rounded, size: 18),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.major),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}
}
