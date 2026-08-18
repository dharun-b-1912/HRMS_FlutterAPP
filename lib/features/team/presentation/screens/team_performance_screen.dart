import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/core/widgets/app_avatar.dart';
import 'package:hrms_app/core/widgets/app_button.dart';
import 'package:hrms_app/core/widgets/app_card.dart';
import 'package:hrms_app/core/widgets/app_section_header.dart';
import 'package:hrms_app/core/widgets/team_scope_selector.dart';
import 'package:hrms_app/features/team/presentation/providers/team_scope_provider.dart';

class TeamPerformanceScreen extends ConsumerWidget {
  const TeamPerformanceScreen({super.key});

  static const List<Map<String, dynamic>> _mockTeamPerformance = [
    {
      'name': 'Arun Sharma',
      'role': 'Senior Product Engineer',
      'goalsCompleted': 2,
      'totalGoals': 3,
      'rating': 4.6,
      'status': 'Review Complete',
    },
    {
      'name': 'Priya Patel',
      'role': 'Lead Product Designer',
      'goalsCompleted': 3,
      'totalGoals': 3,
      'rating': 4.8,
      'status': 'Review Complete',
    },
    {
      'name': 'Varun Rao',
      'role': 'Full Stack Developer',
      'goalsCompleted': 1,
      'totalGoals': 3,
      'rating': 4.1,
      'status': 'Self Review Submitted',
    },
    {
      'name': 'Meera Nair',
      'role': 'QA Automation Specialist',
      'goalsCompleted': 2,
      'totalGoals': 2,
      'rating': 4.4,
      'status': 'Review Complete',
    },
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeScope = ref.watch(activeTeamScopeProvider);
    final teamName = activeScope?.name ?? 'Engineering Core Team';

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: Text('Team Performance Reviews', style: AppTextStyles.pageTitle.copyWith(fontSize: 18)),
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

                const AppSectionHeader(title: 'Direct Reports Performance Overview', isEyebrow: true),
                const SizedBox(height: 8),

                ..._mockTeamPerformance.map((member) {
                  final name = member['name'] as String;
                  final rating = member['rating'] as double;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: AppCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      onTap: () => _showReviewDetailModal(context, member),
                      child: Row(
                        children: [
                          AppAvatar(initials: name[0], radius: 18),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(name, style: AppTextStyles.cardTitle),
                                Text('${member['role']} • ${member['goalsCompleted']}/${member['totalGoals']} Goals', style: AppTextStyles.bodySmall),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.statusGreen.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppColors.statusGreen.withValues(alpha: 0.2), width: 0.5),
                            ),
                            child: Text(
                              '★ $rating',
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.statusGreen),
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

  void _showReviewDetailModal(BuildContext context, Map<String, dynamic> member) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceWhite,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Performance Review: ${member['name']}', style: AppTextStyles.titleLarge),
              Text(member['role'] as String, style: AppTextStyles.bodySmall),
              const Divider(height: 20, thickness: 0.5, color: AppColors.borderLight),
              const Text('Active OKRs & Deliverables', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 8),
              const Text('• Core ESS Module Migration (85% Completed)', style: TextStyle(fontSize: 12)),
              const Text('• Design System Tokens Rollout (100% Completed)', style: TextStyle(fontSize: 12)),
              const Text('• Team Mentorship & Code Reviews (60% Completed)', style: TextStyle(fontSize: 12)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Overall Score Rating:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  Text('★ ${member['rating']} / 5.0', style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary, fontSize: 15)),
                ],
              ),
              const SizedBox(height: 20),
              AppButton(
                text: 'Submit Manager Assessment',
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Assessment saved successfully ✓'), backgroundColor: AppColors.primary),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
