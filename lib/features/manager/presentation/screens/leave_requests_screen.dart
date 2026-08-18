import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/core/widgets/app_app_bar.dart';
import 'package:hrms_app/core/widgets/app_button.dart';
import 'package:hrms_app/core/widgets/app_card.dart';
import 'package:hrms_app/core/widgets/app_error_state.dart';
import 'package:hrms_app/core/widgets/app_loading.dart';
import 'package:hrms_app/core/widgets/app_status_badge.dart';
import 'package:hrms_app/features/dashboard/presentation/providers/dashboard_provider.dart';

class LeaveRequestsScreen extends ConsumerWidget {
  const LeaveRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(managerDashboardDataProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const AppAppBar(title: 'Team Leave Requests'),
      body: dashboardAsync.when(
        loading: () => const AppLoading(message: 'Loading requests...'),
        error: (err, stack) => AppErrorState(message: err.toString()),
        data: (managerData) {
          final requests = managerData.pendingApprovals;

          if (requests.isEmpty) {
            return const Center(child: Text('No leave requests available for review.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final req = requests[index];

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(req.employeeName, style: AppTextStyles.titleMedium),
                          AppStatusBadge.leave(req.status),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${req.leaveType} • ${req.daysCount} Day(s)',
                        style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text('Reason: "${req.reason}"', style: AppTextStyles.bodySmall),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              text: 'Approve Request',
                              variant: AppButtonVariant.primary,
                              shape: AppButtonShape.pill,
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Approved leave for ${req.employeeName}')),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AppButton(
                              text: 'Reject Request',
                              variant: AppButtonVariant.outline,
                              shape: AppButtonShape.pill,
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Rejected leave for ${req.employeeName}')),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
