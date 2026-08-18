import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/core/widgets/app_app_bar.dart';
import 'package:hrms_app/core/widgets/app_card.dart';
import 'package:hrms_app/core/widgets/app_empty_state.dart';
import 'package:hrms_app/core/widgets/app_error_state.dart';
import 'package:hrms_app/core/widgets/app_list_tile.dart';
import 'package:hrms_app/core/widgets/app_section_header.dart';
import 'package:hrms_app/core/widgets/label_value_row.dart';
import 'package:hrms_app/features/payroll/domain/models/payslip_model.dart';
import 'package:hrms_app/features/payroll/presentation/providers/payroll_provider.dart';
import 'payslip_details_screen.dart';

class PayrollScreen extends ConsumerWidget {
  const PayrollScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentPayrollAsync = ref.watch(currentPayrollProvider);
    final payslipsAsync = ref.watch(payslipsProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const AppAppBar(title: 'Payroll & Payslips'),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(currentPayrollProvider);
            ref.invalidate(payslipsProvider);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Period Header
                    const Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.md),
                      child: Text(
                        'August 2026',
                        style: TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                      ),
                    ),

                    // 1. Dark Forest Net Pay Hero Card (#0B3D23)
                    currentPayrollAsync.when(
                      loading: () => const _PayrollOverviewSkeleton(),
                      error: (err, stack) => AppErrorState(
                        message: 'Unable to load payroll overview. Please try again.',
                        onRetry: () => ref.invalidate(currentPayrollProvider),
                      ),
                      data: (payslip) {
                        if (payslip == null) {
                          return const AppEmptyState(
                            title: 'No Payroll Published',
                            message: 'Your published payroll statements will appear here.',
                            icon: Icons.payments_outlined,
                          );
                        }
                        return _buildNetPayHeroCard(context, payslip);
                      },
                    ),
                    const SizedBox(height: AppSpacing.section),

                    // 2. Action: View Full Payslip (PDF) List-Style CTA
                    currentPayrollAsync.when(
                      loading: () => const SizedBox.shrink(),
                      error: (err, stack) => const SizedBox.shrink(),
                      data: (payslip) {
                        if (payslip == null) return const SizedBox.shrink();
                        return Container(
                          decoration: BoxDecoration(
                            color: AppColors.surfaceWhite,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.borderLight),
                          ),
                          child: AppListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.primarySurface,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.picture_as_pdf_rounded, color: AppColors.primary, size: 20),
                            ),
                            title: 'View Full Payslip (PDF)',
                            subtitle: 'Official salary statement with breakdown & tax details',
                            trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary, size: 20),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => PayslipDetailsScreen(payslipId: payslip.id),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.section),

                    // 3. Earnings & Deductions Breakdown Section
                    currentPayrollAsync.when(
                      loading: () => const SizedBox.shrink(),
                      error: (err, stack) => const SizedBox.shrink(),
                      data: (payslip) {
                        if (payslip == null) return const SizedBox.shrink();
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const AppSectionHeader(title: 'Current Period Breakdown', isEyebrow: true),
                            const SizedBox(height: AppSpacing.compact),
                            _buildBreakdownCard(payslip),
                            const SizedBox(height: AppSpacing.section),
                          ],
                        );
                      },
                    ),

                    // 4. Payslip History Logs (Simple Clean Rows)
                    const AppSectionHeader(title: 'Payslip History', isEyebrow: true),
                    const SizedBox(height: AppSpacing.compact),
                    payslipsAsync.when(
                      loading: () => const _PayslipHistorySkeleton(),
                      error: (err, stack) => AppErrorState(
                        message: 'Unable to load payslip history. Please try again.',
                        onRetry: () => ref.invalidate(payslipsProvider),
                      ),
                      data: (payslips) => _buildHistoryGroupCard(context, payslips),
                    ),
                    const SizedBox(height: AppSpacing.section),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- DARK FOREST NET PAY HERO CARD (#0B3D23) ---
  Widget _buildNetPayHeroCard(BuildContext context, PayslipModel payslip) {
    final payDateStr = '${payslip.payDate.day} Aug ${payslip.payDate.year}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.primaryDark, // #0B3D23
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(11, 61, 35, 0.25),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'AUGUST 2026',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(color: Color(0xFF4ADE80), shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Paid • $payDateStr',
                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'NET PAY',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            payslip.formattedNetSalary,
            style: AppTextStyles.tabularNumber.copyWith(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          Divider(color: Colors.white.withValues(alpha: 0.15), height: 1),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _HeroMetric(label: 'Gross Earnings', value: payslip.formattedGrossSalary),
              _HeroMetric(label: 'Total Deductions', value: payslip.formattedTotalDeductions),
              _HeroMetric(label: 'Disbursed To', value: 'Direct Bank'),
            ],
          ),
        ],
      ),
    );
  }

  // --- EARNINGS & DEDUCTIONS FINANCIAL BREAKDOWN CARD ---
  Widget _buildBreakdownCard(PayslipModel payslip) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // EARNINGS SECTION
          const Text('Earnings', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 10),
          LabelValueRow(label: 'Basic Salary', value: PayslipModel.formatAmount(30000)),
          LabelValueRow(label: 'HRA', value: PayslipModel.formatAmount(15000)),
          LabelValueRow(label: 'Special Allowance', value: PayslipModel.formatAmount(20000)),
          LabelValueRow(label: 'Other Allowance', value: PayslipModel.formatAmount(3000)),
          const SizedBox(height: 6),
          Divider(height: 1, thickness: 0.5, color: AppColors.borderLight),
          const SizedBox(height: 8),
          LabelValueRow(label: 'Total Gross Earnings', value: PayslipModel.formatAmount(68000), isBold: true),
          const SizedBox(height: 16),

          // DEDUCTIONS SECTION (No red used)
          const Text('Deductions', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 10),
          LabelValueRow(label: 'PF (Provident Fund)', value: PayslipModel.formatAmount(1800)),
          LabelValueRow(label: 'PT (Professional Tax)', value: PayslipModel.formatAmount(200)),
          LabelValueRow(label: 'Income Tax (TDS)', value: PayslipModel.formatAmount(20000)),
          LabelValueRow(label: 'Other Deductions', value: PayslipModel.formatAmount(1000)),
          const SizedBox(height: 6),
          Divider(height: 1, thickness: 0.5, color: AppColors.borderLight),
          const SizedBox(height: 8),
          LabelValueRow(label: 'Total Deductions', value: PayslipModel.formatAmount(23000), isBold: true),
          const SizedBox(height: 16),

          // NET PAY EMPHASIS ROW (#14532D)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Net Take Home Pay',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primary),
                ),
                Text(
                  payslip.formattedNetSalary,
                  style: AppTextStyles.tabularNumber.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- HISTORY LIST (SIMPLE CLEAN ROWS, NO GIANT CARDS) ---
  Widget _buildHistoryGroupCard(BuildContext context, List<PayslipModel> payslips) {
    if (payslips.isEmpty) {
      return const AppEmptyState(
        title: 'No Payslip History',
        message: 'Your past payslips will be listed here after publication.',
        icon: Icons.history_edu_outlined,
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: List.generate(payslips.length, (index) {
          final payslip = payslips[index];
          final isLast = index == payslips.length - 1;
          final payDateStr = '${payslip.payDate.day}/${payslip.payDate.month}/${payslip.payDate.year}';

          return Column(
            children: [
              AppListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.receipt_long_rounded, color: AppColors.primary, size: 18),
                ),
                title: payslip.payrollPeriod,
                subtitle: 'Pay Date: $payDateStr',
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      payslip.formattedNetSalary,
                      style: AppTextStyles.tabularNumber.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary, size: 18),
                  ],
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PayslipDetailsScreen(payslipId: payslip.id),
                    ),
                  );
                },
              ),
              if (!isLast)
                const Divider(height: 1, thickness: 0.5, color: AppColors.borderLight),
            ],
          );
        }),
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  final String label;
  final String value;

  const _HeroMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 10)),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTextStyles.tabularNumber.copyWith(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _PayrollOverviewSkeleton extends StatelessWidget {
  const _PayrollOverviewSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 160,
      decoration: BoxDecoration(
        color: AppColors.primaryDark.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}

class _PayslipHistorySkeleton extends StatelessWidget {
  const _PayslipHistorySkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
    );
  }
}
