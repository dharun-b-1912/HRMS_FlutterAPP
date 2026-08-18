import 'package:flutter/material.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_radius.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';

class AvatarListTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? statusLabel;
  final Color? statusColor;
  final String avatarText;
  final VoidCallback? onTap;

  const AvatarListTile({
    super.key,
    required this.title,
    required this.subtitle,
    this.statusLabel,
    this.statusColor,
    required this.avatarText,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final statusBg = (statusColor ?? AppColors.statusGreen).withValues(alpha: 0.12);
    final statusFg = statusColor ?? AppColors.statusGreen;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.borderMd,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.primaryLight,
              child: Text(
                avatarText,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTextStyles.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (statusLabel != null) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: AppRadius.borderChip,
                ),
                child: Text(
                  statusLabel!,
                  style: TextStyle(
                    color: statusFg,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
