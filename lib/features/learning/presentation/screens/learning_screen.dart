import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/core/widgets/app_app_bar.dart';
import 'package:hrms_app/core/widgets/app_button.dart';
import 'package:hrms_app/core/widgets/app_card.dart';
import 'package:hrms_app/core/widgets/app_error_state.dart';
import 'package:hrms_app/core/widgets/app_list_tile.dart';
import 'package:hrms_app/core/widgets/app_loading.dart';
import 'package:hrms_app/core/widgets/app_status_badge.dart';
import 'package:hrms_app/features/learning/domain/models/learning_model.dart';
import 'package:hrms_app/features/learning/presentation/providers/learning_provider.dart';

class LearningScreen extends ConsumerStatefulWidget {
  const LearningScreen({super.key});

  @override
  ConsumerState<LearningScreen> createState() => _LearningScreenState();
}

class _LearningScreenState extends ConsumerState<LearningScreen> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final learningDataAsync = ref.watch(learningDataProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const AppAppBar(
        title: 'Learning',
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(learningDataProvider);
          },
          child: learningDataAsync.when(
            loading: () => const AppLoading(message: 'Loading assigned learning...'),
            error: (err, stack) => AppErrorState(
              message: 'Unable to load learning data. Please check connection.',
              onRetry: () => ref.invalidate(learningDataProvider),
            ),
            data: (data) {
              final inProgress = data.inProgress;
              final completed = data.completed;
              final available = data.available;
              final certs = data.certifications;

              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Segmented Control (My Learning | Completed | Certifications)
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryBg,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              _buildSegmentTab('My Learning', 0),
                              _buildSegmentTab('Completed', 1),
                              _buildSegmentTab('Certifications', 2),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.section),

                        if (_selectedTab == 0) ...[
                          // In Progress Learning Section
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: const [
                              Text('In Progress', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                              Text('View all', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary)),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.compact),
                          if (inProgress.isNotEmpty)
                            ...inProgress.map((course) => _CourseCard(course: course))
                          else
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Text('No courses currently in progress.', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                            ),
                          const SizedBox(height: AppSpacing.section),

                          // Upcoming & Scheduled Training
                          const Text('Upcoming Training', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                          const SizedBox(height: AppSpacing.compact),
                          if (available.isNotEmpty)
                            ...available.map((course) => _CourseCard(course: course))
                          else
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Text('No upcoming training scheduled.', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                            ),
                          const SizedBox(height: AppSpacing.section),
                        ] else if (_selectedTab == 1) ...[
                          const Text('Completed Courses', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                          const SizedBox(height: AppSpacing.compact),
                          if (completed.isNotEmpty)
                            _buildCompletedGroupCard(context, completed)
                          else
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Text('No completed courses found.', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                            ),
                          const SizedBox(height: AppSpacing.section),
                        ] else ...[
                          const Text('Certifications', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                          const SizedBox(height: AppSpacing.compact),
                          if (certs.isNotEmpty)
                            ...certs.map((cert) => _CertCard(cert: cert))
                          else
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Text('No certifications earned yet.', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                            ),
                          const SizedBox(height: AppSpacing.section),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSegmentTab(String title, int index) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTab = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompletedGroupCard(BuildContext context, List<LearningCourse> completed) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: List.generate(completed.length, (index) {
          final course = completed[index];
          final isLast = index == completed.length - 1;

          return Column(
            children: [
              AppListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 18),
                ),
                title: course.title,
                subtitle: '${course.category} • Completed • ${course.durationHours} Hours',
                trailing: const AppStatusBadge(
                  statusText: 'Completed',
                  bgColor: AppColors.primarySurface,
                  textColor: AppColors.primary,
                ),
                onTap: () {},
              ),
              if (!isLast) const Divider(height: 1, thickness: 0.5, color: AppColors.borderLight),
            ],
          );
        }),
      ),
    );
  }
}



class _CourseCard extends StatelessWidget {
  final LearningCourse course;

  const _CourseCard({required this.course});

  @override
  Widget build(BuildContext context) {
    final pctInt = (course.progress * 100).toInt();
    final isUpcoming = course.status == 'Assigned' || course.status == 'Upcoming';

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.compact),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    course.category,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                ),
                AppStatusBadge(
                  statusText: course.status,
                  bgColor: course.status == 'In Progress' ? AppColors.primarySurface : AppColors.secondaryBg,
                  textColor: course.status == 'In Progress' ? AppColors.primary : AppColors.textSecondary,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(course.title, style: AppTextStyles.cardTitle),
            const SizedBox(height: 4),
            Text(course.description, style: AppTextStyles.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 12),

            if (isUpcoming) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.event_rounded, size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text(course.dueDate, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.secondaryBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text('Online', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                  ),
                ],
              ),
            ] else ...[
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: course.progress,
                        minHeight: 6,
                        backgroundColor: const Color(0xFFE6E9E6), // #E6E9E6 background
                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary), // Forest progress
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '$pctInt%',
                    style: AppTextStyles.tabularNumber.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Due ${course.dueDate}',
                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                  AppButton(
                    text: 'Continue',
                    variant: AppButtonVariant.primary,
                    height: 32,
                    onPressed: () {},
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CertCard extends StatelessWidget {
  final CertificationModel cert;

  const _CertCard({required this.cert});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.compact),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.workspace_premium_rounded, color: AppColors.primary, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(cert.title, style: AppTextStyles.cardTitle),
                      const SizedBox(height: 2),
                      Text(cert.issuingAuthority, style: AppTextStyles.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Issued: ${cert.issueDate}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                Text('Valid until: ${cert.issueDate}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: AppButton(
                text: 'View Certificate',
                variant: AppButtonVariant.outline,
                height: 32,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Opening certificate for ${cert.title}... ✓'),
                      backgroundColor: AppColors.primary,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
