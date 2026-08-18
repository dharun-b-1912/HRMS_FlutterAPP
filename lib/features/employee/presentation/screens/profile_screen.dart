import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hrms_app/app/config/app_config.dart';
import 'package:hrms_app/app/router/route_names.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/core/widgets/app_app_bar.dart';
import 'package:hrms_app/core/widgets/app_avatar.dart';
import 'package:hrms_app/core/widgets/app_button.dart';
import 'package:hrms_app/core/widgets/app_card.dart';
import 'package:hrms_app/core/widgets/app_empty_state.dart';
import 'package:hrms_app/core/widgets/app_error_state.dart';
import 'package:hrms_app/core/widgets/app_loading.dart';
import 'package:hrms_app/core/widgets/app_section_header.dart';
import 'package:hrms_app/core/widgets/app_status_badge.dart';
import 'package:hrms_app/core/widgets/app_text_field.dart';
import 'package:hrms_app/core/widgets/label_value_row.dart';
import 'package:hrms_app/core/widgets/stat_strip.dart';
import 'package:hrms_app/features/attendance/domain/models/attendance_record_model.dart';
import 'package:hrms_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import 'package:hrms_app/features/auth/presentation/widgets/account_role_switcher_bottom_sheet.dart';
import 'package:hrms_app/features/employee/domain/models/employee_profile_model.dart';
import 'package:hrms_app/features/employee/presentation/providers/profile_provider.dart';
import 'package:hrms_app/shared/models/user_role.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final testState = ref.watch(testAccountNotifierProvider);
    final profileAsync = ref.watch(profileProvider);
    final isDevMode = AppConfig.current.enableMockData;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const AppAppBar(title: 'Profile', showBackButton: false),
      body: profileAsync.when(
        loading: () => const AppLoading(message: 'Loading employee profile...'),
        error: (err, stack) => AppErrorState(
          message: 'Unable to load profile: ${err.toString()}',
          onRetry: () => ref.refresh(profileProvider),
        ),
        data: (profileData) {
          final user = authState.user;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Section 1: Deep Forest Hero Header Card (#0B3D23)
                    GestureDetector(
                      onTap: () {
                        if (isDevMode) {
                          AccountRoleSwitcherBottomSheet.show(context);
                        }
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.primaryDark, // #0B3D23 Deep Forest
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.primary),
                        ),
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Stack(
                                  children: [
                                    AppAvatar(
                                      imageUrl: user?.avatarUrl ?? profileData.avatarUrl,
                                      initials: user?.initials ?? profileData.initials,
                                      radius: 36,
                                      backgroundColor: AppColors.primaryMedium,
                                    ),
                                    if (isDevMode)
                                      Positioned(
                                        right: 0,
                                        bottom: 0,
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: const BoxDecoration(
                                            color: AppColors.primary,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(Icons.swap_horiz_rounded, color: Colors.white, size: 14),
                                        ),
                                      ),
                                  ],
                                ),
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    side: const BorderSide(color: Colors.white38),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  ),
                                  icon: const Icon(Icons.edit_rounded, size: 14, color: Colors.white),
                                  label: const Text('Edit Info', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                  onPressed: () => _showEditContactBottomSheet(context, ref, profileData),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Wrap(
                                        crossAxisAlignment: WrapCrossAlignment.center,
                                        spacing: 8,
                                        runSpacing: 4,
                                        children: [
                                          Text(
                                            user?.fullName ?? profileData.fullName,
                                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                                          ),
                                          AppStatusBadge.attendance(AttendanceStatus.present),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${profileData.employment.designation.isNotEmpty ? profileData.employment.designation : "UI/UX Designer"} • ${profileData.employment.department}',
                                        style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.15),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          'ID: ${profileData.employment.employeeId}',
                                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                                        ),
                                      ),
                                      if (isDevMode) ...[
                                        const SizedBox(height: 8),
                                        Text(
                                          'Tap header to switch test role context',
                                          style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.7), fontWeight: FontWeight.w500),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Inline 3-Column Stat Strip
                    StatStrip(
                      item1: const StatStripItem(value: '2.5 Yrs', label: 'Years of Service'),
                      item2: const StatStripItem(value: '96%', label: 'Attendance (Mo)', valueColor: AppColors.success),
                      item3: testState.role == UserRole.hr
                          ? const StatStripItem(value: '48 Emps', label: 'Org Headcount', valueColor: AppColors.primary)
                          : const StatStripItem(value: '14 Days', label: 'Leave Balance', valueColor: AppColors.primary),
                    ),
                    const SizedBox(height: AppSpacing.section),

                    // Section 2: Employment Master Details (Read-Only)
                    const AppSectionHeader(title: 'Employment Master Details', isEyebrow: true),
                    const SizedBox(height: AppSpacing.compact),
                    AppCard(
                      child: Column(
                        children: [
                          LabelValueRow(label: 'Employee Code', value: profileData.employment.employeeId),
                          LabelValueRow(label: 'Designation Title', value: profileData.employment.designation),
                          LabelValueRow(label: 'Department', value: profileData.employment.department),
                          LabelValueRow(label: 'Reporting Manager', value: profileData.employment.reportingManager),
                          LabelValueRow(label: 'Date of Joining', value: profileData.employment.dateOfJoining),
                          LabelValueRow(label: 'Employment Type', value: profileData.employment.employmentType),
                          LabelValueRow(
                            label: 'Work Mode',
                            value: profileData.employment.workMode,
                            showDivider: false,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.section),

                    // Section 3: Personal & Contact Information
                    AppSectionHeader(
                      title: 'Personal & Contact Information',
                      isEyebrow: true,
                      actionTitle: 'Edit',
                      onActionTap: () => _showEditContactBottomSheet(context, ref, profileData),
                    ),
                    const SizedBox(height: AppSpacing.compact),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LabelValueRow(label: 'Work Email (Official)', value: profileData.contact.workEmail),
                          LabelValueRow(label: 'Phone Number', value: profileData.contact.phoneNumber),
                          LabelValueRow(label: 'Personal Email', value: profileData.contact.personalEmail),
                          LabelValueRow(
                            label: 'Current Address',
                            value: profileData.contact.currentAddress,
                            showDivider: true,
                          ),
                          const SizedBox(height: 12),

                          // Emergency Contact Sub-block
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.primarySurface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.emergency_rounded, color: Colors.white, size: 16),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Emergency Contact',
                                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                                      ),
                                      Text(
                                        '${profileData.emergencyContact.name} (${profileData.emergencyContact.relationship})',
                                        style: AppTextStyles.cardTitle.copyWith(fontSize: 13),
                                      ),
                                      Text(
                                        profileData.emergencyContact.phone,
                                        style: AppTextStyles.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.section),

                    // Section 4: Bank & Statutory Identifiers (Masked)
                    const AppSectionHeader(title: 'Bank & Statutory Identifiers', isEyebrow: true),
                    const SizedBox(height: AppSpacing.compact),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LabelValueRow(label: 'Disbursement Bank', value: profileData.bankStatutory.disbursementBank),
                          LabelValueRow(label: 'Masked Account No.', value: profileData.bankStatutory.maskedAccountNumber),
                          LabelValueRow(label: 'IFSC Code', value: profileData.bankStatutory.ifscCode),
                          LabelValueRow(label: 'Income Tax PAN', value: profileData.bankStatutory.maskedPanNumber),
                          LabelValueRow(
                            label: 'PF UAN Number',
                            value: profileData.bankStatutory.maskedUanNumber,
                            showDivider: true,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(Icons.lock_outline_rounded, size: 14, color: AppColors.textSecondary),
                              const SizedBox(width: 6),
                              const Expanded(
                                child: Text(
                                  'Statutory details are masked & require HR verification.',
                                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                ),
                              ),
                              AppButton(
                                text: 'Request Change',
                                variant: AppButtonVariant.outline,
                                height: 32,
                                onPressed: () => context.push(RouteNames.requests),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.section),

                    // Section 5: Assigned IT Hardware Assets
                    const AppSectionHeader(title: 'Assigned IT Hardware Assets', isEyebrow: true),
                    const SizedBox(height: AppSpacing.compact),
                    if (profileData.hardwareAssets.isEmpty)
                      const AppEmptyState(
                        icon: Icons.laptop_chromebook_rounded,
                        title: 'No hardware assets assigned',
                        message: 'Company hardware assets assigned to you will appear here.',
                      )
                    else
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.surfaceWhite,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.borderLight),
                        ),
                        child: Column(
                          children: profileData.hardwareAssets.map((asset) {
                            return ListTile(
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.primarySurface,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  asset.category == 'Laptop' ? Icons.laptop_mac_rounded : Icons.desktop_windows_rounded,
                                  color: AppColors.primary,
                                  size: 18,
                                ),
                              ),
                              title: Text(asset.assetName, style: AppTextStyles.cardTitle.copyWith(fontSize: 14)),
                              subtitle: Text('Asset ID: ${asset.assetTag} • S/N: ${asset.serialNumber}', style: AppTextStyles.bodySmall),
                              trailing: const AppStatusBadge(
                                statusText: 'Assigned',
                                bgColor: AppColors.primarySurface,
                                textColor: AppColors.primary,
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.section),

                    // Logout Action Button
                    AppButton(
                      text: 'Logout Session',
                      variant: AppButtonVariant.danger,
                      icon: Icons.logout_rounded,
                      onPressed: () async {
                        await ref.read(authNotifierProvider.notifier).logout();
                        if (context.mounted) {
                          context.go(RouteNames.login);
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.major),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showEditContactBottomSheet(BuildContext context, WidgetRef ref, EmployeeProfileModel profile) {
    final phoneController = TextEditingController(text: profile.contact.phoneNumber);
    final emailController = TextEditingController(text: profile.contact.personalEmail);
    final addressController = TextEditingController(text: profile.contact.currentAddress);
    final emergencyNameController = TextEditingController(text: profile.emergencyContact.name);
    final emergencyPhoneController = TextEditingController(text: profile.emergencyContact.phone);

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
            bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Edit Personal Contact Details', style: AppTextStyles.titleLarge),
                const SizedBox(height: 2),
                const Text('Update your personal phone number, email, address, and emergency contact.', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                const SizedBox(height: 16),

                AppTextField(
                  label: 'Phone Number',
                  controller: phoneController,
                ),
                const SizedBox(height: 12),

                AppTextField(
                  label: 'Personal Email',
                  controller: emailController,
                ),
                const SizedBox(height: 12),

                AppTextField(
                  label: 'Current Address',
                  controller: addressController,
                ),
                const SizedBox(height: 16),

                const Text('Emergency Contact Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary)),
                const SizedBox(height: 8),

                AppTextField(
                  label: 'Contact Name',
                  controller: emergencyNameController,
                ),
                const SizedBox(height: 12),

                AppTextField(
                  label: 'Contact Phone',
                  controller: emergencyPhoneController,
                ),
                const SizedBox(height: 20),

                AppButton(
                  text: 'Save Contact Changes',
                  variant: AppButtonVariant.primary,
                  onPressed: () async {
                    final newContact = profile.contact.copyWith(
                      phoneNumber: phoneController.text,
                      personalEmail: emailController.text,
                      currentAddress: addressController.text,
                    );
                    final newEmergency = profile.emergencyContact.copyWith(
                      name: emergencyNameController.text,
                      phone: emergencyPhoneController.text,
                    );

                    final repo = ref.read(profileRepositoryProvider);
                    await repo.updateContactInfo(newContact, newEmergency);
                    ref.invalidate(profileProvider);

                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Contact information updated successfully! ✓'),
                          backgroundColor: AppColors.primary,
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
