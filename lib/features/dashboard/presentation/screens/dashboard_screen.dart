import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/core/widgets/app_segmented_toggle.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import 'package:hrms_app/features/dashboard/presentation/providers/dashboard_view_mode_provider.dart';
import 'package:hrms_app/features/dashboard/presentation/widgets/personal_dashboard_view.dart';
import 'package:hrms_app/features/dashboard/presentation/widgets/team_view_content.dart';
import 'package:hrms_app/shared/models/role_permissions.dart';
import 'package:hrms_app/shared/models/user_role.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final testState = ref.watch(testAccountNotifierProvider);
    final role = testState.role;
    final viewMode = ref.watch(dashboardViewModeProvider);

    final hasTeamCapability = RolePermissions.showsTeamStatus(role) ||
        RolePermissions.showsHrTools(role);

    final firstOptionLabel = role == UserRole.hr
        ? 'Org View'
        : 'Team View';

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: Column(
          children: [
            if (hasTeamCapability) ...[
              Container(
                color: AppColors.surfaceWhite,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 10),
                child: AppSegmentedToggle(
                  firstOption: firstOptionLabel,
                  secondOption: 'My View',
                  isSecondSelected: viewMode == DashboardViewMode.myView,
                  onChanged: (isMyView) {
                    ref.read(dashboardViewModeProvider.notifier).state =
                        isMyView ? DashboardViewMode.myView : DashboardViewMode.teamView;
                  },
                ),
              ),
              const Divider(height: 1, color: AppColors.borderLight),
            ],
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                switchInCurve: Curves.easeInOut,
                switchOutCurve: Curves.easeInOut,
                child: (!hasTeamCapability || viewMode == DashboardViewMode.myView)
                    ? const PersonalDashboardView(key: ValueKey('myView'))
                    : const TeamViewContent(key: ValueKey('teamView')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
