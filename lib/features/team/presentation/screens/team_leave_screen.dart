import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/core/theme/status_color_mapper.dart';
import 'package:hrms_app/core/widgets/app_avatar.dart';
import 'package:hrms_app/core/widgets/app_card.dart';
import 'package:hrms_app/core/widgets/app_section_header.dart';
import 'package:hrms_app/core/widgets/app_status_badge.dart';
import 'package:hrms_app/core/widgets/team_scope_selector.dart';
import 'package:hrms_app/features/leave/domain/models/leave_request_model.dart';
import 'package:hrms_app/features/team/presentation/providers/team_scope_provider.dart';

class TeamLeaveScreen extends ConsumerWidget {
  const TeamLeaveScreen({super.key});

  static const List<Map<String, dynamic>> _mockTeamLeaves = [
    {
      'memberName': 'Rajesh Kumar',
      'role': 'Engineering Manager',
      'leaveType': 'Casual Leave',
      'dates': '18 Feb – 20 Feb 2026',
      'days': 3.0,
      'status': LeaveStatus.approved,
    },
    {
      'memberName': 'Priya Patel',
      'role': 'Lead Product Designer',
      'leaveType': 'Sick Leave',
      'dates': '22 Feb 2026',
      'days': 1.0,
      'status': LeaveStatus.pending,
    },
    {
      'memberName': 'Varun Rao',
      'role': 'Full Stack Developer',
      'leaveType': 'Earned Leave',
      'dates': '01 Mar – 05 Mar 2026',
      'days': 5.0,
      'status': LeaveStatus.approved,
    },
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeScope = ref.watch(activeTeamScopeProvider);
    final teamName = activeScope?.name ?? 'Engineering Core Team';

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: Text('Team Leave Schedule', style: AppTextStyles.pageTitle.copyWith(fontSize: 18)),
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
                Text('Scope: $teamName', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),

                // Grouped Upcoming Leaves
                const AppSectionHeader(title: "Who's On Leave When", isEyebrow: true),
                const SizedBox(height: 8),
                ..._mockTeamLeaves.map((item) {
                  final leaveType = item['leaveType'] as String;
                  final typeColor = colorForLeaveTypeName(leaveType);
                  final status = item['status'] as LeaveStatus;
                  final memberName = item['memberName'] as String;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: AppCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      child: Row(
                        children: [
                          AppAvatar(
                            initials: memberName[0],
                            radius: 18,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(memberName, style: AppTextStyles.cardTitle),
                                    AppStatusBadge.leave(status),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${item['leaveType']} • ${item['dates']} (${item['days']} Days)',
                                  style: AppTextStyles.bodySmall.copyWith(color: typeColor, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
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
