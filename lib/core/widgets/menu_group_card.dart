import 'package:flutter/material.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_radius.dart';
import 'package:hrms_app/app/theme/app_shadows.dart';
import 'menu_group_row.dart';

class MenuGroupCard extends StatelessWidget {
  final List<MenuGroupRow> children;

  const MenuGroupCard({
    super.key,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();

    final List<Widget> columnChildren = [];

    for (int i = 0; i < children.length; i++) {
      columnChildren.add(children[i]);
      if (i < children.length - 1) {
        columnChildren.add(
          const Divider(
            height: 1,
            thickness: 0.5,
            color: AppColors.borderLight,
            indent: 14,
            endIndent: 14,
          ),
        );
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: AppRadius.borderCard,
        border: Border.all(color: AppColors.borderLight, width: 1),
        boxShadow: AppShadows.cardShadows,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.borderCard,
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: columnChildren,
        ),
      ),
    );
  }
}
