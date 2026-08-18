import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hrms_app/app/router/route_names.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_radius.dart';
import 'package:hrms_app/app/theme/app_shadows.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/core/widgets/app_button.dart';
import 'package:hrms_app/core/widgets/app_card.dart';
import 'package:hrms_app/core/widgets/app_section_header.dart';
import 'package:hrms_app/core/widgets/app_status_badge.dart';
import 'package:hrms_app/core/widgets/label_value_row.dart';
import 'package:hrms_app/core/widgets/stat_strip.dart';
import 'package:hrms_app/features/manager/domain/models/team_member_model.dart';
import 'package:url_launcher/url_launcher.dart';

class TeamMemberDetailScreen extends StatelessWidget {
  final TeamMemberModel member;

  const TeamMemberDetailScreen({super.key, required this.member});

  String _formatDate(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final uri = Uri.parse('tel:$phoneNumber');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _sendEmail(String email) async {
    final uri = Uri.parse('mailto:$email');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final photoUrl = member.profileImageUrl ?? member.avatarUrl;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. Option B Photo Hero Section with Overlapping Action Buttons
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                // Full-bleed Photo Hero Card (~340px height)
                Container(
                  height: 340,
                  width: double.infinity,
                  color: AppColors.primaryDark,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Full-bleed photo or fallback forest green gradient
                      if (photoUrl != null && photoUrl.isNotEmpty)
                        CachedNetworkImage(
                          imageUrl: photoUrl,
                          fit: BoxFit.cover,
                          errorWidget: (context, url, error) => _buildFallbackHeroGradient(),
                        )
                      else
                        _buildFallbackHeroGradient(),

                      // Dark Gradient Scrim (transparent top -> ~85% black bottom)
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.15),
                              Colors.black.withValues(alpha: 0.45),
                              Colors.black.withValues(alpha: 0.88),
                            ],
                            stops: const [0.0, 0.45, 1.0],
                          ),
                        ),
                      ),

                      // Overlaid Text Info at Bottom of Hero
                      Positioned(
                        left: AppSpacing.lg,
                        right: AppSpacing.lg,
                        bottom: 36,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    member.name,
                                    style: AppTextStyles.pageTitle.copyWith(
                                      fontSize: 24,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                AppStatusBadge.attendance(member.todayStatus, isLight: true),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${member.role} • ${member.department}',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: Colors.white.withValues(alpha: 0.80),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Floating Top-Bar Buttons (Inset ~16px)
                Positioned(
                  top: MediaQuery.of(context).padding.top + 8,
                  left: AppSpacing.lg,
                  right: AppSpacing.lg,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Floating circular back button
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.35),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back_outlined, color: Colors.white, size: 20),
                          onPressed: () => context.pop(),
                        ),
                      ),

                      // Overflow options button
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.35),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.more_vert_outlined, color: Colors.white, size: 20),
                          onPressed: () {},
                        ),
                      ),
                    ],
                  ),
                ),

                // 2. Action Buttons (Anchored at hero bottom edge, overlapping transition)
                Positioned(
                  bottom: -20,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Primary Call Button (Pill shape)
                      AppButton(
                        text: 'Call Member',
                        icon: Icons.phone_outlined,
                        variant: AppButtonVariant.primary,
                        shape: AppButtonShape.pill,
                        height: 40,
                        onPressed: () => _makePhoneCall(member.phone),
                      ),
                      const SizedBox(width: 10),

                      // Secondary Mail Button (Circular/Square)
                      InkWell(
                        onTap: () => _sendEmail(member.email),
                        borderRadius: AppRadius.borderPill,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceWhite,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.borderLight, width: 1),
                            boxShadow: AppShadows.cardShadows,
                          ),
                          child: const Icon(
                            Icons.email_outlined,
                            color: AppColors.textPrimary,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // 3. Content Below Hero
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Stat Strip
                      const StatStrip(
                        item1: StatStripItem(value: '96%', label: 'Attendance (Mo)', valueColor: AppColors.statusGreen),
                        item2: StatStripItem(value: '2.5 Yrs', label: 'Service Years'),
                        item3: StatStripItem(value: '12 Days', label: 'Leave Balance', valueColor: AppColors.statusBlue),
                      ),
                      const SizedBox(height: 20),

                      // Employee Details Card
                      const AppSectionHeader(title: 'EMPLOYEE DETAILS', isEyebrow: true),
                      const SizedBox(height: 8),
                      AppCard(
                        child: Column(
                          children: [
                            LabelValueRow(label: 'Employee Code', value: member.employeeId),
                            LabelValueRow(label: 'Department', value: member.department),
                            LabelValueRow(label: 'Designation Role', value: member.role),
                            LabelValueRow(label: 'Date of Joining', value: _formatDate(member.joiningDate)),
                            LabelValueRow(label: 'Work Email', value: member.email),
                            LabelValueRow(label: 'Phone Number', value: member.phone),
                            LabelValueRow(label: 'Employment Status', value: member.employmentStatus.displayName),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Quick Action Navigation Cards
                      const AppSectionHeader(title: 'QUICK ACTIONS', isEyebrow: true),
                      const SizedBox(height: 8),
                      AppCard(
                        onTap: () => context.push(RouteNames.teamAttendance),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.access_time_outlined, color: AppColors.primary, size: 20),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('View Attendance Log', style: AppTextStyles.titleMedium),
                                    Text('Check punch history & shift logs', style: AppTextStyles.bodySmall),
                                  ],
                                ),
                              ],
                            ),
                            const Icon(Icons.chevron_right_outlined, color: AppColors.textSecondary, size: 20),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      AppCard(
                        onTap: () => context.push(RouteNames.teamLeave),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.event_note_outlined, color: AppColors.statusBlue, size: 20),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('View Leave Applications', style: AppTextStyles.titleMedium),
                                    Text('Inspect leave requests & balances', style: AppTextStyles.bodySmall),
                                  ],
                                ),
                              ],
                            ),
                            const Icon(Icons.chevron_right_outlined, color: AppColors.textSecondary, size: 20),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFallbackHeroGradient() {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.heroGradient,
      ),
      alignment: Alignment.center,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 40.0),
        child: Text(
          member.name[0],
          style: AppTextStyles.displayLarge.copyWith(
            fontSize: 64,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
