import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hrms_app/app/router/route_names.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/core/widgets/app_app_bar.dart';
import 'package:hrms_app/core/widgets/app_avatar.dart';
import 'package:hrms_app/core/widgets/app_button.dart';
import 'package:hrms_app/core/widgets/app_section_header.dart';
import 'package:hrms_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import 'package:hrms_app/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:hrms_app/features/team/presentation/providers/team_scope_provider.dart';
import 'package:hrms_app/shared/models/role_permissions.dart';

class MenuScreen extends ConsumerWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final testState = ref.watch(testAccountNotifierProvider);
    final activeTeamScope = ref.watch(activeTeamScopeProvider);
    final unreadCount = ref.watch(unreadNotificationsCountProvider);
    final user = authState.user;
    final role = testState.role;

    final showsTeamSection = RolePermissions.showsTeamManagementSection(role);
    final teamMemberCount = activeTeamScope?.memberCount ?? 12;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const AppAppBar(
        title: 'Menu',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- PROFILE HEADER (#0B3D23 DEEP FOREST ONLY) ---
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.primaryDark, // #0B3D23 Deep Forest
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.primary),
                    ),
                    child: Row(
                      children: [
                        AppAvatar(
                          imageUrl: user?.avatarUrl,
                          initials: user?.initials ?? 'D',
                          radius: 28,
                          backgroundColor: AppColors.primaryMedium,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user?.fullName ?? 'Dharun',
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${user?.designation ?? "UI/UX Designer"} • JCS-EMP-001',
                                style: const TextStyle(fontSize: 12, color: Colors.white70, fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Company: Joy Corporate Solutions',
                                style: TextStyle(fontSize: 11, color: Colors.white60),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            role.displayName,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.section),

                  // 1. MY WORKSPACE
                  const AppSectionHeader(title: 'MY WORKSPACE', isEyebrow: true),
                  const SizedBox(height: AppSpacing.compact),
                  _buildMenuSectionContainer([
                    _MenuItemRow(
                      icon: Icons.access_time_rounded,
                      title: 'Attendance',
                      subtitle: 'Clock in/out, view timesheets & shift logs',
                      onTap: () => context.push(RouteNames.attendance),
                    ),
                    _MenuItemRow(
                      icon: Icons.event_note_rounded,
                      title: 'Leave',
                      subtitle: 'Apply for leave, check balances & history',
                      onTap: () => context.push(RouteNames.leave),
                    ),
                    _MenuItemRow(
                      icon: Icons.assignment_rounded,
                      title: 'My Requests',
                      subtitle: 'Submit & track WFH, expense claims & requests',
                      onTap: () => context.push(RouteNames.requests),
                    ),
                    _MenuItemRow(
                      icon: Icons.receipt_long_rounded,
                      title: 'Payroll & Payslips',
                      subtitle: 'View salary breakdown, payslips & tax slips',
                      onTap: () => context.push(RouteNames.payroll),
                    ),
                    _MenuItemRow(
                      icon: Icons.folder_shared_rounded,
                      title: 'Company Documents',
                      subtitle: 'Access HR policies, handbook & certificates',
                      onTap: () => context.push(RouteNames.documents),
                      isLast: true,
                    ),
                  ]),
                  const SizedBox(height: AppSpacing.section),

                  // 2. GROWTH
                  const AppSectionHeader(title: 'GROWTH', isEyebrow: true),
                  const SizedBox(height: AppSpacing.compact),
                  _buildMenuSectionContainer([
                    _MenuItemRow(
                      icon: Icons.trending_up_rounded,
                      title: 'My Performance',
                      subtitle: 'Track annual goals, OKRs & review feedback',
                      onTap: () => context.push(RouteNames.performance),
                    ),
                    _MenuItemRow(
                      icon: Icons.school_rounded,
                      title: 'Learning',
                      subtitle: 'Assigned courses, training modules & certifications',
                      onTap: () => context.push(RouteNames.learning),
                      isLast: true,
                    ),
                  ]),
                  const SizedBox(height: AppSpacing.section),

                  // 3. COMPANY
                  const AppSectionHeader(title: 'COMPANY', isEyebrow: true),
                  const SizedBox(height: AppSpacing.compact),
                  _buildMenuSectionContainer([
                    _MenuItemRow(
                      icon: Icons.campaign_rounded,
                      title: 'Company Updates',
                      subtitle: 'HR notices, executive circulars & announcements',
                      onTap: () => context.push(RouteNames.communication),
                    ),
                    _MenuItemRow(
                      icon: Icons.notifications_none_rounded,
                      title: 'Notifications',
                      subtitle: 'Personal alerts, approvals & system updates',
                      badgeCount: unreadCount > 0 ? unreadCount : 3,
                      onTap: () => context.push(RouteNames.notifications),
                      isLast: true,
                    ),
                  ]),
                  const SizedBox(height: AppSpacing.section),

                  // 4. TEAM MANAGEMENT (Role Conditional)
                  if (showsTeamSection) ...[
                    const AppSectionHeader(title: 'TEAM MANAGEMENT', isEyebrow: true),
                    const SizedBox(height: AppSpacing.compact),
                    _buildMenuSectionContainer([
                      _MenuItemRow(
                        icon: Icons.people_alt_rounded,
                        title: 'My Team',
                        subtitle: '$teamMemberCount team members & reporting line',
                        onTap: () => context.push(RouteNames.managerTeam),
                      ),
                      _MenuItemRow(
                        icon: Icons.access_time_filled_rounded,
                        title: 'Team Attendance',
                        subtitle: 'Real-time team presence & shift logs',
                        onTap: () => context.push(RouteNames.teamAttendance),
                      ),
                      _MenuItemRow(
                        icon: Icons.event_available_rounded,
                        title: 'Team Leave',
                        subtitle: 'Team leave calendar & availability',
                        onTap: () => context.push(RouteNames.teamLeave),
                      ),
                      _MenuItemRow(
                        icon: Icons.approval_rounded,
                        title: 'Approval Center',
                        subtitle: 'Review & approve leave or expense requests',
                        onTap: () => context.push(RouteNames.managerLeaveRequests),
                      ),
                      _MenuItemRow(
                        icon: Icons.task_alt_rounded,
                        title: 'Team Tasks',
                        subtitle: 'Assign & track team deliverables',
                        onTap: () => context.push(RouteNames.teamTasks),
                      ),
                      _MenuItemRow(
                        icon: Icons.trending_up_rounded,
                        title: 'Performance',
                        subtitle: 'Review team performance & goals',
                        onTap: () => context.push(RouteNames.teamPerformance),
                      ),
                      _MenuItemRow(
                        icon: Icons.school_rounded,
                        title: 'Team Training',
                        subtitle: 'Monitor team skill tracks & courses',
                        onTap: () => context.push(RouteNames.teamTraining),
                      ),
                      _MenuItemRow(
                        icon: Icons.chat_bubble_outline_rounded,
                        title: 'Communication',
                        subtitle: 'Team announcements & discussions',
                        onTap: () => context.push(RouteNames.teamCommunication),
                        isLast: !RolePermissions.showsTeamTrends(role),
                      ),
                      if (RolePermissions.showsTeamTrends(role))
                        _MenuItemRow(
                          icon: Icons.pie_chart_rounded,
                          title: 'Team Reports',
                          subtitle: 'Analytics & headcount metrics',
                          onTap: () => context.push(RouteNames.teamReports),
                          isLast: true,
                        ),
                    ]),
                    const SizedBox(height: AppSpacing.section),
                  ],

                  // 5. HR TOOLS (Role Conditional)
                  if (RolePermissions.showsHrTools(role)) ...[
                    const AppSectionHeader(title: 'HR TOOLS', isEyebrow: true),
                    const SizedBox(height: AppSpacing.compact),
                    _buildMenuSectionContainer([
                      _MenuItemRow(
                        icon: Icons.badge_rounded,
                        title: 'Org Directory',
                        subtitle: 'Company-wide employee directory & contacts',
                        onTap: () => context.push(RouteNames.orgDirectory),
                      ),
                      _MenuItemRow(
                        icon: Icons.campaign_rounded,
                        title: 'Post Announcement',
                        subtitle: 'Broadcast company announcements',
                        onTap: () => context.push(RouteNames.announcementsComposer),
                      ),
                      _MenuItemRow(
                        icon: Icons.pie_chart_rounded,
                        title: 'Org Overview',
                        subtitle: 'Full headcount breakdown & analytics',
                        onTap: () => context.push(RouteNames.orgOverview),
                        isLast: true,
                      ),
                    ]),
                    const SizedBox(height: AppSpacing.section),
                  ],

                  // 6. ACCOUNT
                  const AppSectionHeader(title: 'ACCOUNT', isEyebrow: true),
                  const SizedBox(height: AppSpacing.compact),
                  _buildMenuSectionContainer([
                    _MenuItemRow(
                      icon: Icons.person_outline_rounded,
                      title: 'Profile',
                      subtitle: 'Personal details, employment & emergency contacts',
                      onTap: () => context.push(RouteNames.profile),
                    ),
                    _MenuItemRow(
                      icon: Icons.settings_outlined,
                      title: 'Settings',
                      subtitle: 'App preferences & account management',
                      onTap: () => context.push(RouteNames.settings),
                      isLast: true,
                    ),
                  ]),
                  const SizedBox(height: AppSpacing.section),

                  // 7. BOTTOM SECTION (Help & Support + Logout)
                  const AppSectionHeader(title: 'SUPPORT & SESSION', isEyebrow: true),
                  const SizedBox(height: AppSpacing.compact),
                  _buildMenuSectionContainer([
                    _MenuItemRow(
                      icon: Icons.help_outline_rounded,
                      title: 'Help & Support',
                      subtitle: 'Contact corporate HR helpdesk & FAQs',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('HR Support Helpdesk: support@joycorp.in'),
                            backgroundColor: AppColors.primary,
                          ),
                        );
                      },
                      isLast: true,
                    ),
                  ]),
                  const SizedBox(height: AppSpacing.md),

                  // Visually separate danger Logout CTA
                  AppButton(
                    text: 'Logout',
                    icon: Icons.logout_rounded,
                    variant: AppButtonVariant.danger, // Danger Red
                    onPressed: () async {
                      await ref.read(authNotifierProvider.notifier).logout();
                      if (context.mounted) {
                        context.go(RouteNames.login);
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.major),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuSectionContainer(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite, // White background
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight, width: 1),
      ),
      child: Column(children: children),
    );
  }
}

class _MenuItemRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isLast;
  final int? badgeCount;

  const _MenuItemRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isLast = false,
    this.badgeCount,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface, // Soft forest icon container
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 18, color: AppColors.primary),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTextStyles.titleMedium),
                      const SizedBox(height: 2),
                      Text(subtitle, style: AppTextStyles.bodySmall),
                    ],
                  ),
                ),
                if (badgeCount != null && badgeCount! > 0) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$badgeCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary, size: 20),
              ],
            ),
          ),
        ),
        if (!isLast) const Divider(height: 1, thickness: 0.5, color: AppColors.borderLight),
      ],
    );
  }
}
