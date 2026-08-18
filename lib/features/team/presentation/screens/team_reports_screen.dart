import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/core/widgets/app_button.dart';
import 'package:hrms_app/core/widgets/app_card.dart';
import 'package:hrms_app/core/widgets/app_section_header.dart';
import 'package:hrms_app/core/widgets/team_scope_selector.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import 'package:hrms_app/features/team/presentation/providers/team_scope_provider.dart';
import 'package:hrms_app/shared/models/role_permissions.dart';

class TeamReportsScreen extends ConsumerWidget {
  const TeamReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(testAccountNotifierProvider).role;
    final activeScope = ref.watch(activeTeamScopeProvider);
    final teamName = activeScope?.name ?? 'Engineering Core Team';

    // Gate: Manager & Admin only
    if (!RolePermissions.showsTeamTrends(role)) {
      return Scaffold(
        appBar: AppBar(title: const Text('Team Analytics Reports')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24.0),
            child: Text(
              'Access Restricted: Team Reports & Analytics are accessible to Managers and Admins only.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: Text('Team Reports & Analytics', style: AppTextStyles.pageTitle.copyWith(fontSize: 18)),
        backgroundColor: AppColors.surfaceWhite,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12.0),
            child: TeamScopeSelector(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Scope: $teamName', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w600)),
                    AppButton(
                      text: 'Export Report',
                      icon: Icons.download_rounded,
                      variant: AppButtonVariant.outline,
                      height: 32,
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Report export initiated. Detailed CSV/PDF export is managed via Web Portal.')),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 1. Monthly Attendance Trend Chart (fl_chart)
                const AppSectionHeader(title: 'Monthly Attendance Trend (%)', isEyebrow: true),
                const SizedBox(height: 8),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Average Attendance Rate: 94.2%', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 180,
                        child: LineChart(
                          LineChartData(
                            gridData: const FlGridData(show: false),
                            titlesData: FlTitlesData(
                              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (val, meta) {
                                    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
                                    if (val.toInt() >= 0 && val.toInt() < days.length) {
                                      return Text(days[val.toInt()], style: const TextStyle(fontSize: 10, color: AppColors.textSecondary));
                                    }
                                    return const Text('');
                                  },
                                ),
                              ),
                            ),
                            borderData: FlBorderData(show: false),
                            lineBarsData: [
                              LineChartBarData(
                                spots: const [
                                  FlSpot(0, 92),
                                  FlSpot(1, 96),
                                  FlSpot(2, 94),
                                  FlSpot(3, 98),
                                  FlSpot(4, 91),
                                ],
                                isCurved: true,
                                color: AppColors.primary,
                                barWidth: 3,
                                isStrokeCapRound: true,
                                dotData: const FlDotData(show: true),
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: AppColors.primary.withValues(alpha: 0.08),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // 2. Leave Types Utilization Bar Chart (fl_chart)
                const AppSectionHeader(title: 'Leave Types Distribution (Days Used)', isEyebrow: true),
                const SizedBox(height: 8),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Total Days On Leave This Quarter: 14.5 Days', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 160,
                        child: BarChart(
                          BarChartData(
                            gridData: const FlGridData(show: false),
                            titlesData: FlTitlesData(
                              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (val, meta) {
                                    const labels = ['Casual', 'Sick', 'Earned'];
                                    if (val.toInt() >= 0 && val.toInt() < labels.length) {
                                      return Text(labels[val.toInt()], style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600));
                                    }
                                    return const Text('');
                                  },
                                ),
                              ),
                            ),
                            borderData: FlBorderData(show: false),
                            barGroups: [
                              BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: 6, color: AppColors.statusBlue, width: 24, borderRadius: BorderRadius.circular(4))]),
                              BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 3.5, color: AppColors.statusPink, width: 24, borderRadius: BorderRadius.circular(4))]),
                              BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: 5, color: AppColors.accentMint, width: 24, borderRadius: BorderRadius.circular(4))]),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
