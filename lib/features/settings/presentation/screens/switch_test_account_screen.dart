import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/app/router/route_names.dart';
import 'package:hrms_app/core/widgets/app_app_bar.dart';
import 'package:hrms_app/core/widgets/app_avatar.dart';
import 'package:hrms_app/core/widgets/app_button.dart';
import 'package:hrms_app/core/widgets/app_card.dart';
import 'package:hrms_app/features/auth/data/repositories/test_account_repository.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';

class SwitchTestAccountScreen extends ConsumerWidget {
  const SwitchTestAccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final testState = ref.watch(testAccountNotifierProvider);
    final activeAccount = testState.activeAccount;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: const AppAppBar(title: 'Switch Test Account'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Dev Banner Notice
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.developer_mode_rounded, color: AppColors.primary, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'DEVELOPMENT TEST MODE',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary, letterSpacing: 0.5),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Select any role below to instantly switch application state and test role-based UI.',
                          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimaryLight),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Text('Available Test Accounts (${TestAccountRepository.allTestAccounts.length})', style: AppTextStyles.sectionHeading),
            const SizedBox(height: 10),

            ...TestAccountRepository.allTestAccounts.map((account) {
              final isActive = activeAccount.role == account.role;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                child: AppCard(
                  onTap: () async {
                    if (isActive) return;
                    await ref.read(testAccountNotifierProvider.notifier).switchAccount(account.role);

                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Switched to ${account.name} (${account.role.displayName})'),
                          backgroundColor: AppColors.primary,
                          duration: const Duration(seconds: 2),
                        ),
                      );

                      context.go(RouteNames.dashboard);
                    }
                  },
                  border: isActive
                      ? Border.all(color: AppColors.primary, width: 2)
                      : Border.all(color: AppColors.borderLight),
                  child: Row(
                    children: [
                      AppAvatar(
                        initials: account.name[0],
                        radius: 22,
                        backgroundColor: isActive ? AppColors.primary : AppColors.textSecondaryLight,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(account.name, style: AppTextStyles.cardTitle),
                                if (account.isDefault) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.borderLight,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text('DEFAULT', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.textSecondaryLight)),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${account.role.displayName} • ${account.department}',
                              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
                            ),
                            Text(
                              'ID: ${account.employeeId} • ${account.email}',
                              style: AppTextStyles.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      if (isActive)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.successBg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_rounded, color: AppColors.success, size: 14),
                              SizedBox(width: 4),
                              Text('Active', style: TextStyle(color: AppColors.success, fontWeight: FontWeight.bold, fontSize: 11)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 16),
            Center(
              child: AppButton(
                text: 'Reset to Default (Arun Kumar - Employee)',
                variant: AppButtonVariant.outline,
                onPressed: () async {
                  await ref.read(testAccountNotifierProvider.notifier).resetToDefault();
                  if (context.mounted) {
                    context.go(RouteNames.employeeDashboard);
                  }
                },
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
