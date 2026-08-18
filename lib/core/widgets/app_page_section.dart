import 'package:flutter/material.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/core/widgets/app_section_header.dart';

class AppPageSection extends StatelessWidget {
  final String? title;
  final String? actionTitle;
  final VoidCallback? onActionTap;
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const AppPageSection({
    super.key,
    this.title,
    this.actionTitle,
    this.onActionTap,
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.only(bottom: AppSpacing.section),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            AppSectionHeader(
              title: title!,
              actionTitle: actionTitle,
              onActionTap: onActionTap,
            ),
            const SizedBox(height: AppSpacing.compact),
          ],
          child,
        ],
      ),
    );
  }
}
