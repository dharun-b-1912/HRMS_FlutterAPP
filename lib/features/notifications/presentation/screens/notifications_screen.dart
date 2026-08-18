import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hrms_app/app/router/route_names.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/core/widgets/app_app_bar.dart';
import 'package:hrms_app/core/widgets/app_chip.dart';
import 'package:hrms_app/core/widgets/app_empty_state.dart';
import 'package:hrms_app/core/widgets/app_error_state.dart';
import 'package:hrms_app/core/widgets/app_section_header.dart';
import 'package:hrms_app/features/notifications/domain/models/notification_model.dart';
import 'package:hrms_app/features/notifications/presentation/providers/notifications_provider.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final notificationsAsync = ref.watch(notificationsNotifierProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppAppBar(
        title: 'Notifications',
        actions: [
          TextButton(
            onPressed: () {
              ref.read(notificationsNotifierProvider.notifier).markAllAsRead();
            },
            child: const Text(
              'Mark all as read',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            await ref.read(notificationsNotifierProvider.notifier).loadNotifications();
          },
          child: notificationsAsync.when(
            loading: () => const _NotificationSkeletonList(),
            error: (err, stack) => AppErrorState(
              message: 'Unable to load notifications. Please check connection.',
              onRetry: () => ref.read(notificationsNotifierProvider.notifier).loadNotifications(),
            ),
            data: (rawNotifs) {
              final notifications = rawNotifs.where((n) {
                if (_selectedFilter == 'Unread') return !n.isRead;
                if (_selectedFilter == 'Important') return n.priority == 'Important' || n.priority == 'Urgent' || n.priority == 'High';
                return true;
              }).toList();

              if (notifications.isEmpty) {
                return const Center(
                  child: AppEmptyState(
                    title: "You're all caught up!",
                    message: 'No new notifications to display right now.',
                    icon: Icons.notifications_off_outlined,
                  ),
                );
              }

              // Group notifications into TODAY, YESTERDAY, EARLIER
              final todayNotifs = notifications.where((n) => n.dateGroup == 'TODAY').toList();
              final yesterdayNotifs = notifications.where((n) => n.dateGroup == 'YESTERDAY').toList();
              final earlierNotifs = notifications.where((n) => n.dateGroup == 'EARLIER').toList();

              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Filter Chips (All | Unread | Important)
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: ['All', 'Unread', 'Important'].map((filter) {
                              final isSelected = _selectedFilter == filter;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: AppChip(
                                  label: filter,
                                  isSelected: isSelected,
                                  onTap: () {
                                    setState(() {
                                      _selectedFilter = filter;
                                    });
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),

                        if (todayNotifs.isNotEmpty) ...[
                          const AppSectionHeader(title: 'TODAY', isEyebrow: true),
                          const SizedBox(height: AppSpacing.compact),
                          _buildNotificationList(context, ref, todayNotifs),
                          const SizedBox(height: AppSpacing.section),
                        ],

                        if (yesterdayNotifs.isNotEmpty) ...[
                          const AppSectionHeader(title: 'YESTERDAY', isEyebrow: true),
                          const SizedBox(height: AppSpacing.compact),
                          _buildNotificationList(context, ref, yesterdayNotifs),
                          const SizedBox(height: AppSpacing.section),
                        ],

                        if (earlierNotifs.isNotEmpty) ...[
                          const AppSectionHeader(title: 'EARLIER', isEyebrow: true),
                          const SizedBox(height: AppSpacing.compact),
                          _buildNotificationList(context, ref, earlierNotifs),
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

  // --- NOTIFICATION ITEMS LIST CONTAINER ---
  Widget _buildNotificationList(BuildContext context, WidgetRef ref, List<NotificationModel> list) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: List.generate(list.length, (index) {
          final item = list[index];
          final isLast = index == list.length - 1;

          return Column(
            children: [
              InkWell(
                onTap: () async {
                  await ref.read(notificationsNotifierProvider.notifier).markAsRead(item.id);
                  if (context.mounted) {
                    _navigateToContext(context, item);
                  }
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: item.isRead ? AppColors.surfaceWhite : AppColors.primarySurface, // Subtle forest tint for unread
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Icon Container (Forest icon on soft background)
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: item.isRead ? AppColors.secondaryBg : AppColors.surfaceWhite,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          _getSourceIcon(item.sourceModule),
                          color: item.isRead ? AppColors.textSecondary : AppColors.primary,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Content: Title, Message, Metadata
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    item.title,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: item.isRead ? FontWeight.w600 : FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  item.formattedTime,
                                  style: AppTextStyles.bodySmall.copyWith(
                                    fontSize: 11,
                                    color: item.isRead ? AppColors.textMuted : AppColors.primary,
                                    fontWeight: item.isRead ? FontWeight.normal : FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.message,
                              style: TextStyle(
                                fontSize: 12,
                                color: item.isRead ? AppColors.textSecondary : AppColors.textPrimary,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Unread Forest Dot Indicator
                      if (!item.isRead) ...[
                        const SizedBox(width: 8),
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(top: 4),
                          decoration: const BoxDecoration(
                            color: AppColors.primary, // Forest dot
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (!isLast)
                const Divider(height: 1, thickness: 0.5, color: AppColors.borderLight),
            ],
          );
        }),
      ),
    );
  }

  IconData _getSourceIcon(String sourceModule) {
    switch (sourceModule.toLowerCase()) {
      case 'leave':
        return Icons.calendar_today_rounded;
      case 'payroll':
        return Icons.receipt_long_rounded;
      case 'requests':
        return Icons.assignment_turned_in_rounded;
      case 'documents':
        return Icons.folder_special_rounded;
      case 'attendance':
        return Icons.access_time_filled_rounded;
      case 'hr':
        return Icons.campaign_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  void _navigateToContext(BuildContext context, NotificationModel notif) {
    final refType = notif.referenceType?.toLowerCase() ?? '';
    final sourceMod = notif.sourceModule.toLowerCase();

    if (refType == 'leave_request' || sourceMod == 'leave') {
      context.push(RouteNames.leave);
    } else if (refType == 'payslip' || sourceMod == 'payroll') {
      context.push(RouteNames.payroll);
    } else if (refType == 'document' || sourceMod == 'documents') {
      context.push(RouteNames.documents);
    } else if (refType == 'request' || sourceMod == 'requests') {
      context.push(RouteNames.requests);
    } else if (refType == 'attendance_correction' || sourceMod == 'attendance') {
      context.push(RouteNames.attendance);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(notif.title),
          backgroundColor: AppColors.primary,
        ),
      );
    }
  }
}

class _NotificationSkeletonList extends StatelessWidget {
  const _NotificationSkeletonList();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: List.generate(
          4,
          (index) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            height: 70,
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderLight),
            ),
          ),
        ),
      ),
    );
  }
}
