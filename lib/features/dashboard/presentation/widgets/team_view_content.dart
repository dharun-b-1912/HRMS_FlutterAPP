import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_radius.dart';
import 'package:hrms_app/app/theme/app_shadows.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/app/router/route_names.dart';
import 'package:hrms_app/core/theme/status_color_mapper.dart';
import 'package:hrms_app/core/widgets/app_button.dart';
import 'package:hrms_app/core/widgets/app_card.dart';
import 'package:hrms_app/core/widgets/app_section_header.dart';
import 'package:hrms_app/core/widgets/app_status_badge.dart';
import 'package:hrms_app/core/widgets/avatar_stack.dart';
import 'package:hrms_app/core/widgets/team_scope_selector.dart';
import 'package:hrms_app/features/attendance/domain/models/attendance_record_model.dart';
import 'package:hrms_app/features/team/presentation/providers/team_scope_provider.dart';

class TeamViewContent extends ConsumerWidget {
  const TeamViewContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeScope = ref.watch(activeTeamScopeProvider);
    final memberCount = activeScope?.memberCount ?? 8;
    final teamName = activeScope?.name ?? 'Engineering Core Team';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Hero Card (Team Command Center - Hero Shadow & Forest Green Gradient)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: AppColors.heroGradient,
                  borderRadius: AppRadius.borderCard,
                  boxShadow: AppShadows.heroShadows,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Expanded(
                          child: Text(
                            'TEAM WORKSPACE',
                            style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                          ),
                        ),
                        TeamScopeSelector(),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Team Command Center',
                            style: AppTextStyles.titleLarge.copyWith(color: Colors.white),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.refresh_rounded, color: Colors.white70, size: 20),
                          tooltip: 'Refresh Team Metrics',
                          onPressed: () {
                            ref.invalidate(availableTeamScopesProvider);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Live operational status for $teamName',
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () => context.push(RouteNames.managerTeam),
                      borderRadius: AppRadius.borderPill,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: AppRadius.borderPill,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const AvatarStack(
                              imageUrls: [null, null, null, null, null],
                              initialsList: ['R', 'S', 'V', 'A', 'P'],
                              radius: 10,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Direct Reports: $memberCount Members',
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 2. 6-Stat Live Grid
              Row(
                children: [
                  Text('Live Operations', style: AppTextStyles.sectionHeading),
                  const SizedBox(width: 8),
                  AppStatusBadge.attendance(AttendanceStatus.present),
                ],
              ),
              const SizedBox(height: 10),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                childAspectRatio: 1.8,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                children: [
                  _StatTile(
                    title: 'Total Members',
                    value: '$memberCount',
                    subtitle: 'Assigned Scope',
                    icon: Icons.people_alt_rounded,
                    color: AppColors.primary,
                    onTap: () => context.push(RouteNames.managerTeam),
                  ),
                  _StatTile(
                    title: 'Present Today',
                    value: '${(memberCount * 0.75).round()}',
                    subtitle: 'On Duty',
                    icon: Icons.check_circle_rounded,
                    color: colorForAttendanceStatus(AttendanceStatus.present),
                    onTap: () => context.push(RouteNames.teamAttendance),
                  ),
                  _StatTile(
                    title: 'Absent Today',
                    value: '${(memberCount * 0.1).round()}',
                    subtitle: 'Unexcused / Off',
                    icon: Icons.cancel_rounded,
                    color: colorForAttendanceStatus(AttendanceStatus.absent),
                    onTap: () => context.push(RouteNames.teamAttendance),
                  ),
                  _StatTile(
                    title: 'Late Arrival',
                    value: '1',
                    subtitle: 'Delayed Punches',
                    icon: Icons.alarm_rounded,
                    color: colorForAttendanceStatus(AttendanceStatus.late),
                    onTap: () => context.push(RouteNames.teamAttendance),
                  ),
                  _StatTile(
                    title: 'Working WFH',
                    value: '${(memberCount * 0.15).round()}',
                    subtitle: 'Remote Approved',
                    icon: Icons.home_work_rounded,
                    color: colorForAttendanceStatus(AttendanceStatus.onLeave),
                    onTap: () => context.push(RouteNames.teamLeave),
                  ),
                  _StatTile(
                    title: 'Pending Approvals',
                    value: '2',
                    subtitle: 'Requires Action',
                    icon: Icons.pending_actions_rounded,
                    color: AppColors.statusOrange,
                    onTap: () => context.push(RouteNames.managerLeaveRequests),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // 3. Needs Your Attention Card
              const AppSectionHeader(title: 'Needs Your Attention', isEyebrow: true),
              const SizedBox(height: 8),
              AppCard(
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.statusOrange.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.warning_amber_rounded, color: AppColors.statusOrange, size: 18),
                      ),
                      title: Text('2 Pending Leave Requests', style: AppTextStyles.cardTitle.copyWith(fontSize: 14)),
                      subtitle: const Text('Arun Kumar & Rajesh P. submitted requests past SLA', style: TextStyle(fontSize: 11)),
                      trailing: AppButton(
                        text: 'Review',
                        variant: AppButtonVariant.outline,
                        height: 32,
                        onPressed: () => context.push(RouteNames.managerLeaveRequests),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 4. Preview Cards for Today's Attendance & Upcoming Leave
              Row(
                children: [
                  Expanded(
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Team Attendance', style: AppTextStyles.cardTitle.copyWith(fontSize: 13)),
                              const Icon(Icons.access_time_filled_rounded, size: 16, color: AppColors.primary),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text('${(memberCount * 0.75).round()}/$memberCount Punched In', style: AppTextStyles.bodySmall),
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerRight,
                            child: AppButton(
                              text: 'View Roster →',
                              variant: AppButtonVariant.outline,
                              height: 30,
                              onPressed: () => context.push(RouteNames.teamAttendance),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Upcoming Leave', style: AppTextStyles.cardTitle.copyWith(fontSize: 13)),
                              const Icon(Icons.event_available_rounded, size: 16, color: AppColors.statusBlue),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text('1 Member On Leave Tomorrow', style: AppTextStyles.bodySmall),
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerRight,
                            child: AppButton(
                              text: 'View Schedule →',
                              variant: AppButtonVariant.outline,
                              height: 30,
                              onPressed: () => context.push(RouteNames.teamLeave),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _StatTile({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      accentColor: color,
      padding: const EdgeInsets.all(10),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 18),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
