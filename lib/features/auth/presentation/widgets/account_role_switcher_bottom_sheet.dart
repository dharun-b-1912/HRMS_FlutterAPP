import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/app/config/app_config.dart';
import 'package:hrms_app/app/router/route_names.dart';
import 'package:hrms_app/core/widgets/app_avatar.dart';
import 'package:hrms_app/core/widgets/app_card.dart';
import 'package:hrms_app/features/auth/data/repositories/test_account_repository.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import 'package:hrms_app/features/attendance/presentation/providers/attendance_provider.dart';
import 'package:hrms_app/features/dashboard/presentation/providers/dashboard_provider.dart';

class AccountRoleSwitcherBottomSheet extends ConsumerWidget {
  const AccountRoleSwitcherBottomSheet({super.key});

  static Future<void> show(BuildContext context) {
    if (!AppConfig.current.enableMockData) return Future.value();

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (context) => const AccountRoleSwitcherBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final testState = ref.watch(testAccountNotifierProvider);
    final activeAccount = testState.activeAccount;

    return Material(
      color: AppColors.surfaceWhite,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.md,
        ),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.8,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Drag Handle
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.borderLight,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Title & Dev Mode Badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Switch Account', style: AppTextStyles.titleLarge),
                          const SizedBox(height: 2),
                          Text(
                            'Select role context to inspect UI & features',
                            style: AppTextStyles.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.primarySurface,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                      ),
                      child: const Text(
                        'DEV MODE',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Current Active Account Header Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 1),
                  ),
                  child: Row(
                    children: [
                      AppAvatar(
                        initials: activeAccount.name[0],
                        radius: 22,
                        backgroundColor: AppColors.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(activeAccount.name, style: AppTextStyles.titleMedium.copyWith(color: AppColors.primary)),
                            const SizedBox(height: 2),
                            Text(
                              '${activeAccount.roleLabel} • Joy Corporate Solutions',
                              style: AppTextStyles.bodySmall.copyWith(color: AppColors.primary, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'ACTIVE',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.section),

                Text(
                  'Available Role Contexts',
                  style: AppTextStyles.sectionHeading,
                ),
                const SizedBox(height: AppSpacing.compact),

                // Accounts List
                ...TestAccountRepository.allTestAccounts.map((account) {
                  final isActive = activeAccount.role == account.role;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: AppCard(
                      onTap: () async {
                        if (isActive) {
                          Navigator.pop(context);
                          return;
                        }

                        // Switch active test role
                        await ref.read(testAccountNotifierProvider.notifier).switchAccount(account.role);

                        // Invalidate role-dependent providers to prevent stale state display
                        ref.invalidate(employeeDashboardDataProvider);
                        ref.invalidate(managerDashboardDataProvider);
                        ref.invalidate(todayAttendanceProvider);

                        if (context.mounted) {
                          Navigator.pop(context);

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Switched to ${account.name} (${account.roleLabel})'),
                              backgroundColor: AppColors.primary,
                              duration: const Duration(seconds: 2),
                            ),
                          );

                          context.go(RouteNames.dashboard);
                        }
                      },
                      backgroundColor: isActive ? AppColors.primarySurface : AppColors.surfaceWhite,
                      border: isActive
                          ? Border.all(color: AppColors.primary, width: 1.5)
                          : Border.all(color: AppColors.borderLight, width: 1),
                      child: Row(
                        children: [
                          AppAvatar(
                            initials: account.name[0],
                            radius: 18,
                            backgroundColor: isActive ? AppColors.primary : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  account.name,
                                  style: AppTextStyles.cardTitle.copyWith(
                                    color: isActive ? AppColors.primary : AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${account.roleLabel} (${account.department})',
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: isActive ? AppColors.primary : AppColors.textSecondary,
                                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            isActive ? Icons.check_circle_rounded : Icons.radio_button_off_rounded,
                            color: isActive ? AppColors.primary : AppColors.textMuted,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
