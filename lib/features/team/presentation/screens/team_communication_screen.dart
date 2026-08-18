import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/core/widgets/app_button.dart';
import 'package:hrms_app/core/widgets/app_card.dart';
import 'package:hrms_app/core/widgets/app_chip.dart';
import 'package:hrms_app/core/widgets/app_section_header.dart';
import 'package:hrms_app/core/widgets/app_text_field.dart';
import 'package:hrms_app/core/widgets/team_scope_selector.dart';
import 'package:hrms_app/features/team/presentation/providers/team_scope_provider.dart';

class TeamCommunicationScreen extends ConsumerStatefulWidget {
  const TeamCommunicationScreen({super.key});

  @override
  ConsumerState<TeamCommunicationScreen> createState() => _TeamCommunicationScreenState();
}

class _TeamCommunicationScreenState extends ConsumerState<TeamCommunicationScreen> {
  final List<Map<String, String>> _teamPosts = [
    {
      'id': 'post-1',
      'title': 'Q1 Sprint 4 Technical Sync & Code Freeze',
      'summary': 'Code freeze for Q1 release candidate is set for Thursday 5 PM. Please get all PRs reviewed.',
      'author': 'Arun Sharma (Team Lead)',
      'date': 'Today • 10:00 AM',
      'category': 'Team Sync',
    },
    {
      'id': 'post-2',
      'title': 'New Code Review Guidelines & Riverpod Standards',
      'summary': 'Please review the updated guidelines for StateNotifier migration in our team repo wiki.',
      'author': 'Rajesh Kumar (Engineering Manager)',
      'date': '14 Feb 2026',
      'category': 'Guidelines',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final activeScope = ref.watch(activeTeamScopeProvider);
    final teamName = activeScope?.name ?? 'Engineering Core Team';

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: Text('Team Broadcasts', style: AppTextStyles.pageTitle.copyWith(fontSize: 18)),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showPostToTeamBottomSheet(context),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.campaign_rounded, color: Colors.white),
        label: const Text('Post to Team', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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

                AppSectionHeader(
                  title: 'Team Announcements (${_teamPosts.length})',
                  isEyebrow: true,
                  actionTitle: 'Post to Team',
                  onActionTap: () => _showPostToTeamBottomSheet(context),
                ),
                const SizedBox(height: 8),

                ..._teamPosts.map((post) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              AppChip(
                                label: post['category']!,
                                backgroundColor: AppColors.primary.withValues(alpha: 0.08),
                                textColor: AppColors.primary,
                              ),
                              Text(post['date']!, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(post['title']!, style: AppTextStyles.cardTitle),
                          const SizedBox(height: 4),
                          Text(post['summary']!, style: AppTextStyles.bodySmall),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(Icons.person_outline_rounded, size: 14, color: AppColors.textSecondary),
                              const SizedBox(width: 4),
                              Text(post['author']!, style: AppTextStyles.bodySmall),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showPostToTeamBottomSheet(BuildContext context) {
    final titleController = TextEditingController();
    final bodyController = TextEditingController();
    String category = 'Team Sync';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceWhite,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Post Announcement to Team', style: AppTextStyles.titleLarge),
              const SizedBox(height: 4),
              const Text('Broadcast updates directly to direct report team members.', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: const [
                  DropdownMenuItem(value: 'Team Sync', child: Text('Team Sync')),
                  DropdownMenuItem(value: 'Guidelines', child: Text('Guidelines')),
                  DropdownMenuItem(value: 'Sprint Update', child: Text('Sprint Update')),
                ],
                onChanged: (val) {
                  if (val != null) category = val;
                },
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Announcement Title',
                hint: 'e.g. Code freeze for Q1 release',
                controller: titleController,
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Message Body',
                hint: 'Enter message details for team...',
                controller: bodyController,
              ),
              const SizedBox(height: 20),
              AppButton(
                text: 'Publish Team Broadcast',
                onPressed: () {
                  if (titleController.text.trim().isEmpty) return;
                  setState(() {
                    _teamPosts.insert(0, {
                      'id': 'post-${DateTime.now().millisecondsSinceEpoch}',
                      'title': titleController.text.trim(),
                      'summary': bodyController.text.trim().isEmpty ? titleController.text.trim() : bodyController.text.trim(),
                      'author': 'Arun Sharma (Team Lead)',
                      'date': 'Just now',
                      'category': category,
                    });
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Team broadcast posted ✓'), backgroundColor: AppColors.primary),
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
