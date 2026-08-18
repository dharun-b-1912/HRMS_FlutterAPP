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
import 'package:hrms_app/core/widgets/app_section_header.dart';
import 'package:hrms_app/core/widgets/app_status_badge.dart';
import 'package:hrms_app/core/widgets/app_text_field.dart';
import 'package:hrms_app/core/widgets/avatar_list_tile.dart';
import 'package:hrms_app/features/performance/domain/models/performance_model.dart';
import 'package:hrms_app/features/performance/presentation/providers/performance_provider.dart';

class PerformanceScreen extends ConsumerWidget {
  const PerformanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final performanceAsync = ref.watch(performanceDataProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const AppAppBar(title: 'Performance'),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(performanceDataProvider);
          },
          child: performanceAsync.when(
            loading: () => const AppLoading(message: 'Loading performance data...'),
            error: (err, stack) => AppErrorState(
              message: 'Unable to load performance data. Please try again.',
              onRetry: () => ref.invalidate(performanceDataProvider),
            ),
            data: (perfData) {
              final cycle = perfData.activeCycle;
              final selfReview = perfData.selfReview;

              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Subtitle
                        const Padding(
                          padding: EdgeInsets.only(bottom: AppSpacing.md),
                          child: Text(
                            '2026 Annual Review',
                            style: TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                          ),
                        ),

                        // 1. Review Hero Card (Subtle Forest Emphasis)
                        _buildHeroCycleCard(context, ref, cycle, selfReview),
                        const SizedBox(height: AppSpacing.section),

                        // 2. Overall Goal Progress Card
                        _buildProgressSummaryCard(context, perfData),
                        const SizedBox(height: AppSpacing.section),

                        // 3. My Goals List
                        const AppSectionHeader(title: 'My Goals', isEyebrow: true),
                        const SizedBox(height: AppSpacing.compact),
                        Column(
                          children: perfData.goals.map((goal) {
                            return _buildGoalCard(context, ref, goal);
                          }).toList(),
                        ),
                        const SizedBox(height: AppSpacing.section),

                        // 4. Self Review Status
                        const AppSectionHeader(title: 'Self Review Status', isEyebrow: true),
                        const SizedBox(height: AppSpacing.compact),
                        _buildSelfReviewCard(context, ref, cycle, selfReview),
                        const SizedBox(height: AppSpacing.section),

                        // 5. Published Manager Feedback
                        const AppSectionHeader(title: 'Published Manager Feedback', isEyebrow: true),
                        const SizedBox(height: AppSpacing.compact),
                        _buildFeedbackCard(context, perfData),
                        const SizedBox(height: AppSpacing.section),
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

  // --- REVIEW HERO CARD WITH SUBTLE FOREST EMPHASIS ---
  Widget _buildHeroCycleCard(BuildContext context, WidgetRef ref, ReviewCycle cycle, SelfReviewModel selfReview) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'CURRENT PERFORMANCE CYCLE',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
              AppStatusBadge(
                statusText: 'Self Review Required',
                bgColor: AppColors.primarySurface,
                textColor: AppColors.primary,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'H1 2026 Annual Performance Review',
            style: AppTextStyles.titleLarge.copyWith(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            '01 Jan 2026 – 31 Dec 2026',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Self-review deadline:', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                    const SizedBox(height: 2),
                    Text(
                      cycle.selfReviewDueDate.isNotEmpty ? cycle.selfReviewDueDate : '15 Dec 2026',
                      style: const TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                AppButton(
                  text: selfReview.status == 'Submitted' ? 'View Review' : 'Complete Self Review',
                  variant: AppButtonVariant.primary,
                  height: 34,
                  onPressed: () => _showSelfReviewBottomSheet(context, ref, cycle, selfReview),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- OVERALL PROGRESS SUMMARY CARD ---
  Widget _buildProgressSummaryCard(BuildContext context, PerformanceDataModel perfData) {
    final overallPct = (perfData.overallProgress * 100).toInt();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Overall Goal Progress', style: AppTextStyles.cardTitle),
              Text(
                '$overallPct%',
                style: AppTextStyles.tabularNumber.copyWith(
                  color: AppColors.primary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: perfData.overallProgress,
              minHeight: 8,
              backgroundColor: AppColors.borderLight,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${perfData.completedGoalsCount} of ${perfData.goals.length} goals completed',
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  // --- GOAL CARD WITH SEMANTIC COLOR BADGES ---
  Widget _buildGoalCard(BuildContext context, WidgetRef ref, PerformanceGoal goal) {
    final pctInt = (goal.progress * 100).toInt();

    // Semantic status badge styling
    Color badgeBg;
    Color badgeText;
    if (goal.status == 'Completed' || goal.progress >= 1.0) {
      badgeBg = AppColors.successBg;
      badgeText = AppColors.success;
    } else if (goal.status == 'At Risk') {
      badgeBg = AppColors.errorBg;
      badgeText = AppColors.error;
    } else {
      badgeBg = AppColors.primarySurface;
      badgeText = AppColors.primary;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(goal.title, style: AppTextStyles.cardTitle),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    goal.status,
                    style: TextStyle(color: badgeText, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(goal.description, style: AppTextStyles.bodySmall),
            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Category: ${goal.category}',
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
                Text(
                  'Due: ${goal.dueDate}',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
              ],
            ),
            const SizedBox(height: 8),

            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: goal.progress,
                      minHeight: 6,
                      backgroundColor: AppColors.borderLight,
                      valueColor: AlwaysStoppedAnimation<Color>(badgeText),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '$pctInt%',
                  style: AppTextStyles.tabularNumber.copyWith(
                    fontSize: 12,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --- SELF REVIEW CARD ---
  Widget _buildSelfReviewCard(BuildContext context, WidgetRef ref, ReviewCycle cycle, SelfReviewModel selfReview) {
    return AppCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: AppColors.primarySurface,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.rate_review_rounded, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Annual Self-Assessment', style: AppTextStyles.cardTitle),
                const SizedBox(height: 2),
                Text('Status: ${selfReview.status} • Due: ${cycle.selfReviewDueDate}', style: AppTextStyles.bodySmall),
              ],
            ),
          ),
          AppButton(
            text: selfReview.status == 'Submitted' ? 'View' : 'Start',
            variant: AppButtonVariant.outline,
            height: 32,
            onPressed: () => _showSelfReviewBottomSheet(context, ref, cycle, selfReview),
          ),
        ],
      ),
    );
  }

  // --- MANAGER FEEDBACK CARD (NO COLORFUL GRAPHICS) ---
  Widget _buildFeedbackCard(BuildContext context, PerformanceDataModel perfData) {
    if (perfData.pastReviews.isEmpty) {
      return const AppCard(
        padding: EdgeInsets.all(20),
        child: Center(
          child: Text('No published manager feedback available yet.'),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: perfData.pastReviews.map((rev) {
          return AvatarListTile(
            title: rev.cycleName,
            subtitle: 'Rating: ${rev.score}/5.0 • ${rev.ratingLabel}\n"${rev.summary}"',
            avatarText: 'M',
            statusLabel: '${rev.score}',
            statusColor: AppColors.primary,
          );
        }).toList(),
      ),
    );
  }

  // --- SELF REVIEW BOTTOM SHEET MODAL ---
  void _showSelfReviewBottomSheet(BuildContext context, WidgetRef ref, ReviewCycle cycle, SelfReviewModel selfReview) {
    final achievementsController = TextEditingController(text: selfReview.achievements);
    final challengesController = TextEditingController(text: selfReview.challenges);
    final learningsController = TextEditingController(text: selfReview.learnings);
    final isSubmitted = selfReview.status == 'Submitted';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            top: AppSpacing.lg,
            bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Self Review', style: AppTextStyles.titleLarge),
                const SizedBox(height: 2),
                Text('Reflect on your accomplishments, challenges, and growth goals.', style: AppTextStyles.bodySmall),
                const SizedBox(height: 16),

                AppTextField(
                  label: 'Achievements',
                  hint: 'Describe your key achievements...',
                  controller: achievementsController,
                  enabled: !isSubmitted,
                ),
                const SizedBox(height: 12),

                AppTextField(
                  label: 'Challenges',
                  hint: 'Describe any obstacles faced...',
                  controller: challengesController,
                  enabled: !isSubmitted,
                ),
                const SizedBox(height: 12),

                AppTextField(
                  label: 'Learnings',
                  hint: 'Describe skills learned & future goals...',
                  controller: learningsController,
                  enabled: !isSubmitted,
                ),
                const SizedBox(height: 20),

                if (!isSubmitted)
                  AppButton(
                    text: 'Submit Self Review',
                    variant: AppButtonVariant.primary,
                    onPressed: () async {
                      final repo = ref.read(performanceRepositoryProvider);
                      await repo.submitSelfReview(
                        cycle.id,
                        achievementsController.text,
                        challengesController.text,
                        learningsController.text,
                      );
                      ref.invalidate(performanceDataProvider);

                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Self-review submitted successfully! ✓'),
                            backgroundColor: AppColors.primary,
                          ),
                        );
                      }
                    },
                  )
                else
                  AppButton(
                    text: 'Close',
                    variant: AppButtonVariant.outline,
                    onPressed: () => Navigator.pop(context),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
