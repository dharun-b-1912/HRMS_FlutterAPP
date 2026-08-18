import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/app/router/route_names.dart';
import 'package:hrms_app/core/widgets/app_avatar.dart';
import 'package:hrms_app/core/widgets/app_card.dart';
import 'package:hrms_app/core/widgets/app_error_state.dart';
import 'package:hrms_app/core/widgets/app_list_tile.dart';
import 'package:hrms_app/core/widgets/app_loading.dart';
import 'package:hrms_app/core/widgets/app_section_header.dart';
import 'package:hrms_app/core/widgets/app_status_badge.dart';
import 'package:hrms_app/features/attendance/domain/models/attendance_record_model.dart';
import 'package:hrms_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:hrms_app/features/dashboard/presentation/providers/dashboard_provider.dart';

class PersonalDashboardView extends ConsumerWidget {
  const PersonalDashboardView({super.key});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final user = authState.user;
    final dashboardAsync = ref.watch(employeeDashboardDataProvider);
    final firstName = user?.firstName ?? 'Arun';

    return dashboardAsync.when(
      loading: () => const AppLoading(message: 'Loading personal overview...'),
      error: (err, stack) => AppErrorState(
        message: 'Unable to load personal dashboard: ${err.toString()}',
        onRetry: () => ref.invalidate(employeeDashboardDataProvider),
      ),
      data: (dashboardData) {
        final today = dashboardData.todayAttendance;
        final isCheckedIn = today.checkInTime != null;
        final isCheckedOut = today.checkOutTime != null;
        final checkInDisplayTime = today.checkInTime ?? '08:56 AM';

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(employeeDashboardDataProvider);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.lg),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. HEADER WITH GENEROUS WHITESPACE
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_getGreeting()},',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                firstName,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Monday, 17 August 2026',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            Stack(
                              children: [
                                InkWell(
                                  onTap: () => context.push(RouteNames.notifications),
                                  borderRadius: BorderRadius.circular(20),
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceWhite,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: AppColors.borderLight),
                                    ),
                                    child: const Icon(
                                      Icons.notifications_none_rounded,
                                      color: AppColors.textPrimary,
                                      size: 20,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  right: 4,
                                  top: 4,
                                  child: Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: AppColors.error,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 12),
                            GestureDetector(
                              onTap: () => context.push(RouteNames.profile),
                              child: AppAvatar(
                                imageUrl: user?.avatarUrl,
                                initials: user?.initials ?? 'A',
                                radius: 20,
                                backgroundColor: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.section),

                    // 2. TODAY'S ATTENDANCE CARD
                    AppCard(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: AppColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    "Today's Attendance",
                                    style: AppTextStyles.cardTitle.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              AppStatusBadge.attendance(AttendanceStatus.present),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              color: AppColors.primarySurface,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      checkInDisplayTime,
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    const Text(
                                      'Checked in',
                                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                                  ),
                                  child: const Icon(Icons.event_available_rounded, color: AppColors.primary, size: 22),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                minimumSize: const Size.fromHeight(44),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: () => context.push(RouteNames.attendance),
                              child: Text(
                                isCheckedIn ? (isCheckedOut ? 'Shift Completed' : 'Check Out') : 'Check Out',
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.section),

                    // 3. QUICK ACTIONS
                    const AppSectionHeader(title: 'Quick Actions', isEyebrow: false),
                    const SizedBox(height: AppSpacing.compact),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      childAspectRatio: 2.6,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      children: [
                        _QuickActionTile(
                          title: 'Attendance',
                          icon: Icons.access_time_rounded,
                          onTap: () => context.push(RouteNames.attendance),
                        ),
                        _QuickActionTile(
                          title: 'Leave',
                          icon: Icons.event_note_rounded,
                          onTap: () => context.push(RouteNames.leave),
                        ),
                        _QuickActionTile(
                          title: 'Requests',
                          icon: Icons.assignment_outlined,
                          onTap: () => context.push(RouteNames.requests),
                        ),
                        _QuickActionTile(
                          title: 'Payslip',
                          icon: Icons.receipt_long_outlined,
                          onTap: () => context.push(RouteNames.payroll),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.section),

                    // 4. NEEDS YOUR ATTENTION
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Needs Your Attention',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                        ),
                        GestureDetector(
                          onTap: () => context.push(RouteNames.requests),
                          child: const Text(
                            'View all',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.compact),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWhite,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Column(
                        children: [
                          AppListTile(
                            leading: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: AppColors.warningBg,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.timer_outlined, color: AppColors.warning, size: 16),
                            ),
                            title: 'Leave request pending approval',
                            subtitle: '2 days ago',
                            onTap: () => context.push(RouteNames.leave),
                          ),
                          const Divider(height: 1, thickness: 0.5, color: AppColors.borderLight),
                          AppListTile(
                            leading: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: AppColors.primarySurface,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.assignment_turned_in_outlined, color: AppColors.primary, size: 16),
                            ),
                            title: 'Self review due in 5 days',
                            subtitle: '2026 Annual Review',
                            onTap: () => context.push(RouteNames.performance),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.section),

                    // 5. SUMMARY
                    Row(
                      children: [
                        Expanded(
                          child: AppCard(
                            onTap: () => context.push(RouteNames.payroll),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('Net Pay', style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
                                    Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: const BoxDecoration(color: AppColors.primarySurface, shape: BoxShape.circle),
                                      child: const Icon(Icons.receipt_outlined, size: 14, color: AppColors.primary),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  '₹45,000.00',
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                ),
                                const SizedBox(height: 2),
                                const Text('Paid • 31 Aug 2026', style: TextStyle(fontSize: 10, color: AppColors.textMuted)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppCard(
                            onTap: () => context.push(RouteNames.performance),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('Goal Progress', style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
                                    const Text('80%', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary)),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: const LinearProgressIndicator(
                                    value: 0.80,
                                    minHeight: 6,
                                    backgroundColor: AppColors.secondaryBg,
                                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text('4 of 5 goals completed', style: TextStyle(fontSize: 10, color: AppColors.textMuted)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.section),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
            ),
            child: Icon(icon, color: AppColors.primary, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
