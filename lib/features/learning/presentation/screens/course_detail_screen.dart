import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/core/widgets/app_app_bar.dart';
import 'package:hrms_app/core/widgets/app_button.dart';
import 'package:hrms_app/core/widgets/app_card.dart';
import 'package:hrms_app/core/widgets/app_chip.dart';
import 'package:hrms_app/core/widgets/app_section_header.dart';
import 'package:hrms_app/core/widgets/app_status_badge.dart';
import 'package:hrms_app/features/learning/domain/models/learning_model.dart';
import 'package:hrms_app/features/learning/presentation/providers/learning_provider.dart';

class CourseDetailScreen extends ConsumerWidget {
  final LearningCourse course;

  const CourseDetailScreen({super.key, required this.course});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCompleted = course.status == 'Completed';

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const AppAppBar(
        title: 'Course Details',
        showBackButton: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero Header Card
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AppChip(
                            label: course.category,
                            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                            textColor: AppColors.primary,
                          ),
                          AppStatusBadge(
                            statusText: course.status,
                            bgColor: isCompleted ? AppColors.successBg : AppColors.infoBg,
                            textColor: isCompleted ? AppColors.statusGreen : AppColors.statusBlue,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(course.title, style: AppTextStyles.titleLarge),
                      const SizedBox(height: 8),
                      Text(course.description, style: AppTextStyles.bodyMedium),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Icon(Icons.person_outline_rounded, size: 16, color: AppColors.textSecondary),
                          const SizedBox(width: 6),
                          Text('Instructor: ${course.instructor}', style: AppTextStyles.bodySmall),
                          const Spacer(),
                          const Icon(Icons.timer_outlined, size: 16, color: AppColors.textSecondary),
                          const SizedBox(width: 6),
                          Text('${course.durationHours} Hours', style: AppTextStyles.bodySmall),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.section),

                // Course Modules Curriculum
                const AppSectionHeader(title: 'Course Curriculum Modules'),
                const SizedBox(height: AppSpacing.compact),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: course.modules.map((mod) {
                      return ListTile(
                        leading: Icon(
                          mod.isCompleted ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                          color: mod.isCompleted ? AppColors.accent : AppColors.textSecondary,
                        ),
                        title: Text(mod.title, style: AppTextStyles.cardTitle.copyWith(fontSize: 14)),
                        subtitle: Text('${mod.durationMinutes} Minutes', style: AppTextStyles.bodySmall),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: AppSpacing.section),

                // Mark Complete CTA Button
                AppButton(
                  text: isCompleted ? 'Completed ✓' : 'Mark Course Complete',
                  icon: isCompleted ? Icons.check_circle_outline_rounded : Icons.school_rounded,
                  variant: isCompleted ? AppButtonVariant.outline : AppButtonVariant.primary,
                  shape: AppButtonShape.pill,
                  onPressed: isCompleted
                      ? null
                      : () async {
                          final repo = ref.read(learningRepositoryProvider);
                          await repo.markCourseComplete(course.id);
                          ref.invalidate(learningDataProvider);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Course marked as complete! 🎉')),
                            );
                            context.pop();
                          }
                        },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
