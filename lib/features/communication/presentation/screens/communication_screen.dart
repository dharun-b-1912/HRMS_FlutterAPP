import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/core/widgets/app_app_bar.dart';
import 'package:hrms_app/core/widgets/app_button.dart';
import 'package:hrms_app/core/widgets/app_card.dart';
import 'package:hrms_app/core/widgets/app_empty_state.dart';
import 'package:hrms_app/core/widgets/app_error_state.dart';
import 'package:hrms_app/core/widgets/app_loading.dart';
import 'package:hrms_app/core/widgets/app_status_badge.dart';
import 'package:hrms_app/features/communication/domain/models/communication_model.dart';
import 'package:hrms_app/features/communication/presentation/providers/communication_provider.dart';

class CommunicationScreen extends ConsumerWidget {
  const CommunicationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feedAsync = ref.watch(communicationFeedProvider);
    final selectedCategory = ref.watch(communicationCategoryFilterProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppAppBar(
        title: 'Company Updates',
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded, color: AppColors.textPrimary, size: 20),
            tooltip: 'Filter Updates',
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(communicationFeedProvider);
          },
          child: feedAsync.when(
            loading: () => const AppLoading(message: 'Loading company updates...'),
            error: (err, stack) => AppErrorState(
              message: 'Unable to load company updates. Please check connection.',
              onRetry: () => ref.invalidate(communicationFeedProvider),
            ),
            data: (feedItems) {
              final filtered = selectedCategory == CommunicationCategory.all
                  ? feedItems
                  : feedItems.where((item) => item.category == selectedCategory).toList();

              if (filtered.isEmpty) {
                return const SingleChildScrollView(
                  physics: AlwaysScrollableScrollPhysics(),
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.xl),
                    child: Center(
                      child: AppEmptyState(
                        title: 'No Company Updates',
                        message: 'Official HR notices, policy updates, and circulars will appear here.',
                        icon: Icons.campaign_outlined,
                      ),
                    ),
                  ),
                );
              }

              final importantItem = feedItems.firstWhere(
                (item) => item.priority == 'Important' || item.priority == 'Urgent',
                orElse: () => feedItems.first,
              );

              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Filter Chips Bar (All | Policy | Memo | Circular | Event)
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: CommunicationCategory.values.map((cat) {
                              final isSelected = selectedCategory == cat;
                              return GestureDetector(
                                onTap: () {
                                  ref.read(communicationCategoryFilterProvider.notifier).state = cat;
                                },
                                child: Container(
                                  margin: const EdgeInsets.only(right: 8),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                                  decoration: BoxDecoration(
                                    color: isSelected ? AppColors.primary : AppColors.secondaryBg,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: isSelected ? AppColors.primary : AppColors.borderLight,
                                    ),
                                  ),
                                  child: Text(
                                    cat.displayName,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                      color: isSelected ? Colors.white : AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // 2. Featured / Important Notice Card
                        if (importantItem.priority == 'Important' || importantItem.priority == 'Urgent') ...[
                          _FeaturedNoticeCard(item: importantItem),
                          const SizedBox(height: AppSpacing.section),
                        ],
                        const SizedBox(height: AppSpacing.md),

                        // Feed Items List
                        ...filtered.map((item) => _AnnouncementCard(item: item)),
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
}

// --- RESTRAINED FEATURED NOTICE CARD ---
class _FeaturedNoticeCard extends ConsumerWidget {
  final CommunicationItem item;

  const _FeaturedNoticeCard({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primarySurface, // Soft forest background
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 1),
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'IMPORTANT',
                  style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  '${item.publishedDate} · ${item.authorName}',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w500),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            item.title,
            style: AppTextStyles.titleLarge.copyWith(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            item.summary,
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: () {
                ref.read(communicationRepositoryProvider).markAsRead(item.id);
                _showNoticeDetailsModal(context, ref, item);
              },
              child: const Text(
                'Read More →',
                style: TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- ANNOUNCEMENT ITEM CARD ---
class _AnnouncementCard extends ConsumerWidget {
  final CommunicationItem item;

  const _AnnouncementCard({required this.item});

  IconData _getCategoryIcon(CommunicationCategory category) {
    switch (category) {
      case CommunicationCategory.policy:
        return Icons.policy_rounded;
      case CommunicationCategory.memo:
        return Icons.note_alt_rounded;
      case CommunicationCategory.circular:
        return Icons.campaign_rounded;
      case CommunicationCategory.event:
        return Icons.event_rounded;
      default:
        return Icons.article_rounded;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.compact),
      child: AppCard(
        onTap: () {
          ref.read(communicationRepositoryProvider).markAsRead(item.id);
          _showNoticeDetailsModal(context, ref, item);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Soft forest icon container
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(_getCategoryIcon(item.category), color: AppColors.primary, size: 16),
                ),
                const SizedBox(width: 8),
                Text(
                  item.category.displayName,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
                ),
                if (item.requiresAcknowledgement) ...[
                  const SizedBox(width: 8),
                  AppStatusBadge(
                    statusText: item.isAcknowledged ? 'Acknowledged ✓' : 'Sign-off Needed',
                    bgColor: item.isAcknowledged ? AppColors.successBg : AppColors.warningBg,
                    textColor: item.isAcknowledged ? AppColors.success : AppColors.warning,
                  ),
                ],
                const Spacer(),
                Text(
                  item.publishedDate,
                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(item.title, style: AppTextStyles.cardTitle),
            const SizedBox(height: 4),
            Text(item.summary, style: AppTextStyles.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Publisher: ${item.authorName}',
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary, size: 18),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// --- READABLE DOCUMENT-STYLE DETAIL MODAL SHEET ---
void _showNoticeDetailsModal(BuildContext context, WidgetRef ref, CommunicationItem item) {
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
          bottom: MediaQuery.of(context).padding.bottom + AppSpacing.lg,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Category & Title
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
                      item.category.displayName,
                      style: const TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Text(item.publishedDate, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
              const SizedBox(height: 10),

              Text(item.title, style: AppTextStyles.titleLarge.copyWith(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('Author: ${item.authorName}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
              const Divider(height: 20, thickness: 0.5, color: AppColors.borderLight),

              // Readable Document Content
              Text(
                item.content.isNotEmpty ? item.content : item.summary,
                style: AppTextStyles.bodyMedium.copyWith(height: 1.5, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 16),

              // Attachment if present
              if (item.attachmentName != null) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.attach_file_rounded, color: AppColors.primary, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item.attachmentName!,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                        ),
                      ),
                      const Icon(Icons.download_rounded, color: AppColors.primary, size: 18),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Policy Acknowledgement Action
              if (item.requiresAcknowledgement) ...[
                const SizedBox(height: 8),
                AppButton(
                  text: item.isAcknowledged ? 'Policy Acknowledged ✓' : 'I Have Read & Acknowledge This Policy',
                  variant: AppButtonVariant.primary,
                  onPressed: item.isAcknowledged
                      ? null
                      : () async {
                          await ref.read(communicationRepositoryProvider).acknowledgeAnnouncement(item.id);
                          ref.invalidate(communicationFeedProvider);

                          if (context.mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Policy acknowledged successfully ✓'),
                                backgroundColor: AppColors.primary,
                              ),
                            );
                          }
                        },
                ),
              ] else
                AppButton(
                  text: 'Close Notice',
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
