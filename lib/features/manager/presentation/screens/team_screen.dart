import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hrms_app/app/router/route_names.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/core/widgets/app_app_bar.dart';
import 'package:hrms_app/core/widgets/app_avatar.dart';
import 'package:hrms_app/core/widgets/app_card.dart';
import 'package:hrms_app/core/widgets/app_error_state.dart';
import 'package:hrms_app/core/widgets/app_loading.dart';
import 'package:hrms_app/core/widgets/app_status_badge.dart';
import 'package:hrms_app/core/widgets/app_text_field.dart';
import 'package:hrms_app/core/widgets/avatar_stack.dart';
import 'package:hrms_app/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:hrms_app/features/manager/domain/models/team_member_model.dart';

class TeamScreen extends ConsumerStatefulWidget {
  const TeamScreen({super.key});

  @override
  ConsumerState<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends ConsumerState<TeamScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedDepartment = 'All';
  EmploymentStatus? _selectedEmploymentStatus; // null means 'All'

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _searchQuery = '';
      _selectedDepartment = 'All';
      _selectedEmploymentStatus = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dashboardAsync = ref.watch(managerDashboardDataProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const AppAppBar(title: 'Team Roster', showBackButton: true),
      body: dashboardAsync.when(
        loading: () => const AppLoading(message: 'Loading team members...'),
        error: (err, stack) => AppErrorState(message: err.toString()),
        data: (managerData) {
          final allMembers = managerData.teamMembers;

          // Extract distinct department list dynamically
          final departments = [
            'All',
            ...allMembers.map((m) => m.department).toSet().toList()..sort(),
          ];

          // Filter members client-side
          final filteredMembers = allMembers.where((member) {
            // Search query filter (name or employee ID substring)
            final matchesQuery = _searchQuery.isEmpty ||
                member.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                member.employeeId.toLowerCase().contains(_searchQuery.toLowerCase());

            // Department filter
            final matchesDepartment = _selectedDepartment == 'All' || member.department == _selectedDepartment;

            // Employment status filter
            final matchesStatus = _selectedEmploymentStatus == null || member.employmentStatus == _selectedEmploymentStatus;

            return matchesQuery && matchesDepartment && matchesStatus;
          }).toList();

          final isFiltered = _searchQuery.isNotEmpty || _selectedDepartment != 'All' || _selectedEmploymentStatus != null;
          final totalCount = allMembers.length;
          final filteredCount = filteredMembers.length;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Search Bar
                    AppTextField(
                      label: 'Search Team Members',
                      hint: 'Search team member name or ID',
                      controller: _searchController,
                      prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 12),

                    // 2. Filters Row (Department & Employment Status Chips + Reset)
                    Row(
                      children: [
                        Expanded(
                          child: _FilterChipButton(
                            label: _selectedDepartment == 'All' ? 'Department: All' : 'Dept: $_selectedDepartment',
                            icon: Icons.business_outlined,
                            isActive: _selectedDepartment != 'All',
                            onTap: () => _showDepartmentPicker(context, departments),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _FilterChipButton(
                            label: _selectedEmploymentStatus == null ? 'Status: All' : _selectedEmploymentStatus!.displayName,
                            icon: Icons.badge_outlined,
                            isActive: _selectedEmploymentStatus != null,
                            onTap: () => _showStatusPicker(context),
                          ),
                        ),
                        if (isFiltered) ...[
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: _resetFilters,
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text(
                              'Reset',
                              style: TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 3. Result Count Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isFiltered ? 'Showing $filteredCount of $totalCount members' : 'Showing $totalCount team members',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
                        ),
                        AvatarStack(
                          imageUrls: filteredMembers.map((m) => m.profileImageUrl ?? m.avatarUrl).toList(),
                          initialsList: filteredMembers.map((m) => m.name[0]).toList(),
                          radius: 12,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // 4. Rich Team Member Cards List
                    if (filteredMembers.isEmpty)
                      const AppCard(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: Text(
                            'No team members match the selected filters.',
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                          ),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredMembers.length,
                        itemBuilder: (context, index) {
                          final member = filteredMembers[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: _RichTeamMemberCard(member: member),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showDepartmentPicker(BuildContext context, List<String> departments) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  child: Text('Filter by Department', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ),
                const Divider(height: 16),
                ...departments.map((dept) {
                  final isSelected = dept == _selectedDepartment;
                  return ListTile(
                    title: Text(dept, style: TextStyle(fontSize: 14, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                    trailing: isSelected ? const Icon(Icons.check_rounded, color: AppColors.primary, size: 20) : null,
                    onTap: () {
                      setState(() => _selectedDepartment = dept);
                      Navigator.pop(context);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showStatusPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  child: Text('Filter by Employment Status', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ),
                const Divider(height: 16),
                ListTile(
                  title: const Text('All Statuses', style: TextStyle(fontSize: 14)),
                  trailing: _selectedEmploymentStatus == null ? const Icon(Icons.check_rounded, color: AppColors.primary, size: 20) : null,
                  onTap: () {
                    setState(() => _selectedEmploymentStatus = null);
                    Navigator.pop(context);
                  },
                ),
                ...EmploymentStatus.values.map((status) {
                  final isSelected = status == _selectedEmploymentStatus;
                  return ListTile(
                    title: Text(status.displayName, style: TextStyle(fontSize: 14, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                    trailing: isSelected ? const Icon(Icons.check_rounded, color: AppColors.primary, size: 20) : null,
                    onTap: () {
                      setState(() => _selectedEmploymentStatus = status);
                      Navigator.pop(context);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  const _FilterChipButton({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        side: BorderSide(color: isActive ? AppColors.primary : AppColors.borderLight),
        backgroundColor: isActive ? AppColors.primary.withValues(alpha: 0.05) : AppColors.surfaceWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: isActive ? AppColors.primary : AppColors.textSecondary),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                color: isActive ? AppColors.primary : AppColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: AppColors.textSecondary),
        ],
      ),
    );
  }
}

class _RichTeamMemberCard extends StatelessWidget {
  final TeamMemberModel member;

  const _RichTeamMemberCard({required this.member});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => context.push(RouteNames.teamMemberDetail, extra: member),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Top Row: Avatar, Name & Role, Employment Status Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppAvatar(
                imageUrl: member.profileImageUrl ?? member.avatarUrl,
                initials: member.name[0],
                radius: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(member.name, style: AppTextStyles.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      member.role,
                      style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary, fontSize: 12),
                    ),
                  ],
                ),
              ),
              AppStatusBadge.employment(member.employmentStatus),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, thickness: 0.5, color: AppColors.borderLight),
          const SizedBox(height: 10),

          // 2. Info Rows (Icon + Text: Department, Email)
          Row(
            children: [
              const Icon(Icons.apartment_rounded, size: 15, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  member.department,
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary, fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.mail_outline_rounded, size: 15, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  member.email,
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary, fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, thickness: 0.5, color: AppColors.borderLight),
          const SizedBox(height: 10),

          // 3. Footer Row: Employee ID & View Profile Link
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ID: ${member.employeeId}',
                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
              ),
              GestureDetector(
                onTap: () => context.push(RouteNames.teamMemberDetail, extra: member),
                child: Row(
                  children: const [
                    Text(
                      'View Profile',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                    SizedBox(width: 2),
                    Icon(Icons.arrow_forward_rounded, size: 14, color: AppColors.primary),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
