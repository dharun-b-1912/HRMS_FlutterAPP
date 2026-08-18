import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/core/widgets/app_app_bar.dart';
import 'package:hrms_app/core/widgets/app_button.dart';
import 'package:hrms_app/core/widgets/app_card.dart';
import 'package:hrms_app/core/widgets/app_chip.dart';
import 'package:hrms_app/core/widgets/app_section_header.dart';
import 'package:hrms_app/core/widgets/app_status_badge.dart';
import 'package:hrms_app/features/communication/domain/models/communication_model.dart';
import 'package:hrms_app/features/communication/presentation/providers/communication_provider.dart';

class AnnouncementDetailScreen extends ConsumerStatefulWidget {
  final CommunicationItem item;

  const AnnouncementDetailScreen({super.key, required this.item});

  @override
  ConsumerState<AnnouncementDetailScreen> createState() => _AnnouncementDetailScreenState();
}

class _AnnouncementDetailScreenState extends ConsumerState<AnnouncementDetailScreen> {
  late bool _isAcknowledged;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _isAcknowledged = widget.item.isAcknowledged;
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const AppAppBar(
        title: 'Announcement Details',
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
                // Header Details Card
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AppChip(
                            label: item.category.displayName,
                            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                            textColor: AppColors.primary,
                          ),
                          if (item.priority == 'Important' || item.priority == 'Urgent')
                            AppStatusBadge(
                              statusText: item.priority,
                              bgColor: AppColors.warningBg,
                              textColor: AppColors.statusOrange,
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(item.title, style: AppTextStyles.titleLarge),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.person_outline_rounded, size: 16, color: AppColors.textSecondary),
                          const SizedBox(width: 6),
                          Text(item.authorName, style: AppTextStyles.bodySmall),
                          const Spacer(),
                          const Icon(Icons.access_time_rounded, size: 16, color: AppColors.textSecondary),
                          const SizedBox(width: 6),
                          Text(item.publishedDate, style: AppTextStyles.bodySmall),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.section),

                // Announcement Body Content
                const AppSectionHeader(title: 'Notice Content'),
                const SizedBox(height: AppSpacing.compact),
                AppCard(
                  child: Text(
                    item.content,
                    style: AppTextStyles.bodyMedium.copyWith(height: 1.6),
                  ),
                ),
                const SizedBox(height: AppSpacing.section),

                // Attachments Card (if available)
                if (item.attachmentName != null) ...[
                  const AppSectionHeader(title: 'Attached Documents'),
                  const SizedBox(height: AppSpacing.compact),
                  AppCard(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.picture_as_pdf_rounded, color: AppColors.accent, size: 24),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.attachmentName!, style: AppTextStyles.cardTitle.copyWith(fontSize: 14)),
                              const SizedBox(height: 2),
                              Text('Official HR Policy Attachment • PDF', style: AppTextStyles.bodySmall),
                            ],
                          ),
                        ),
                        const Icon(Icons.download_rounded, color: AppColors.accent),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.section),
                ],

                // Interactive Employee Acknowledgement Card
                if (item.requiresAcknowledgement) ...[
                  const AppSectionHeader(title: 'Employee Policy Sign-Off'),
                  const SizedBox(height: AppSpacing.compact),
                  AppCard(
                    backgroundColor: _isAcknowledged ? AppColors.successBg.withValues(alpha: 0.5) : AppColors.surfaceWhite,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              _isAcknowledged ? Icons.check_circle_rounded : Icons.assignment_turned_in_rounded,
                              color: _isAcknowledged ? AppColors.statusGreen : AppColors.accent,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _isAcknowledged ? 'Policy Acknowledged' : 'Acknowledgement Required',
                              style: AppTextStyles.cardTitle.copyWith(
                                color: _isAcknowledged ? AppColors.statusGreen : AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _isAcknowledged
                              ? 'Thank you. You have formally acknowledged reading and understanding this company policy.'
                              : 'This announcement contains an official corporate policy change. Please review the details above and confirm your acknowledgement.',
                          style: AppTextStyles.bodySmall,
                        ),
                        if (!_isAcknowledged) ...[
                          const SizedBox(height: 16),
                          AppButton(
                            text: 'I Have Read & Acknowledge This Policy',
                            icon: Icons.done_all_rounded,
                            variant: AppButtonVariant.primary,
                            shape: AppButtonShape.pill,
                            isLoading: _isSubmitting,
                            onPressed: () async {
                              setState(() => _isSubmitting = true);
                              final repo = ref.read(communicationRepositoryProvider);
                              final messenger = ScaffoldMessenger.of(context);
                              await repo.acknowledgeAnnouncement(item.id);
                              ref.invalidate(communicationFeedProvider);
                              if (!mounted) return;
                              setState(() {
                                _isAcknowledged = true;
                                _isSubmitting = false;
                              });
                              messenger.showSnackBar(
                                const SnackBar(content: Text('Policy acknowledgement recorded! ✓')),
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
