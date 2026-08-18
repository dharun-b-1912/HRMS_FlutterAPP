import 'package:flutter/material.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/core/widgets/app_avatar.dart';

class AvatarStack extends StatelessWidget {
  final List<String?> imageUrls;
  final List<String> initialsList;
  final double radius;
  final int maxVisible;

  const AvatarStack({
    super.key,
    required this.imageUrls,
    required this.initialsList,
    this.radius = 14,
    this.maxVisible = 4,
  });

  @override
  Widget build(BuildContext context) {
    final total = initialsList.length;
    if (total == 0) return const SizedBox.shrink();

    final visibleCount = total > maxVisible ? maxVisible : total;
    final overflowCount = total - visibleCount;

    final avatarSize = radius * 2;
    final overlapOffset = radius * 0.8;

    return SizedBox(
      height: avatarSize + 4,
      width: (visibleCount + (overflowCount > 0 ? 1 : 0)) * (avatarSize - overlapOffset) + overlapOffset + 4,
      child: Stack(
        children: [
          for (int i = 0; i < visibleCount; i++)
            Positioned(
              left: i * (avatarSize - overlapOffset),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: AppAvatar(
                  imageUrl: i < imageUrls.length ? imageUrls[i] : null,
                  initials: initialsList[i],
                  radius: radius,
                ),
              ),
            ),
          if (overflowCount > 0)
            Positioned(
              left: visibleCount * (avatarSize - overlapOffset),
              child: Container(
                width: avatarSize + 4,
                height: avatarSize + 4,
                decoration: BoxDecoration(
                  color: AppColors.scaffoldBg,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                alignment: Alignment.center,
                child: Text(
                  '+$overflowCount',
                  style: AppTextStyles.tabularNumber.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
