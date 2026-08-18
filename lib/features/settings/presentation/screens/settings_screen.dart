import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hrms_app/app/config/app_config.dart';
import 'package:hrms_app/app/router/route_names.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/core/widgets/app_app_bar.dart';
import 'package:hrms_app/core/widgets/app_button.dart';
import 'package:hrms_app/core/widgets/app_section_header.dart';
import 'package:hrms_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import 'package:hrms_app/features/auth/presentation/widgets/account_role_switcher_bottom_sheet.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _notificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    final testState = ref.watch(testAccountNotifierProvider);
    final activeAccount = testState.activeAccount;
    final isDevMode = AppConfig.current.enableMockData;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const AppAppBar(title: 'Settings'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. ACCOUNT GROUP
                  const AppSectionHeader(title: 'ACCOUNT', isEyebrow: true),
                  const SizedBox(height: AppSpacing.compact),
                  _buildGroupedSection([
                    _buildSettingTile(
                      icon: Icons.person_outline_rounded,
                      title: 'Profile',
                      subtitle: 'View employee information & contact details',
                      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                      onTap: () => context.push(RouteNames.profile),
                    ),
                    _buildSettingTile(
                      icon: Icons.swap_horiz_rounded,
                      title: 'Switch Account',
                      subtitle: 'Switch active account or role context',
                      trailing: Text(activeAccount.roleLabel, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
                      onTap: () {
                        if (isDevMode) {
                          AccountRoleSwitcherBottomSheet.show(context);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Account switching is available in development mode.'),
                              backgroundColor: AppColors.primary,
                            ),
                          );
                        }
                      },
                      showDivider: false,
                    ),
                  ]),
                  const SizedBox(height: AppSpacing.section),

                  // 2. SECURITY GROUP
                  const AppSectionHeader(title: 'SECURITY', isEyebrow: true),
                  const SizedBox(height: AppSpacing.compact),
                  _buildGroupedSection([
                    _buildSettingTile(
                      icon: Icons.security_rounded,
                      title: 'Security',
                      subtitle: 'Multi-factor authentication & security logs',
                      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                      onTap: () {
                        _showInfoDialog(context, 'Security Policy', 'Multi-factor authentication and security settings are governed by corporate IT policy.');
                      },
                    ),
                    _buildSettingTile(
                      icon: Icons.vpn_key_outlined,
                      title: 'SSO',
                      subtitle: 'Single Sign-On provider status',
                      trailing: const Text('Active', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.success)),
                      onTap: null,
                    ),
                    _buildSettingTile(
                      icon: Icons.lock_outline_rounded,
                      title: 'Password',
                      subtitle: 'Change account password',
                      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                      onTap: () {
                        _showInfoDialog(context, 'Password Management', 'Password updates must be requested through corporate Identity Provider (IdP).');
                      },
                      showDivider: false,
                    ),
                  ]),
                  const SizedBox(height: AppSpacing.section),

                  // 3. PREFERENCES GROUP
                  const AppSectionHeader(title: 'PREFERENCES', isEyebrow: true),
                  const SizedBox(height: AppSpacing.compact),
                  _buildGroupedSection([
                    _buildSettingTile(
                      icon: Icons.notifications_none_rounded,
                      title: 'Notifications',
                      subtitle: 'Push alerts for approvals, leaves & payroll',
                      trailing: Switch.adaptive(
                        value: _notificationsEnabled,
                        activeTrackColor: AppColors.primary,
                        onChanged: (val) {
                          setState(() {
                            _notificationsEnabled = val;
                          });
                        },
                      ),
                      onTap: null,
                    ),
                    _buildSettingTile(
                      icon: Icons.palette_outlined,
                      title: 'Theme',
                      subtitle: 'App appearance theme',
                      trailing: const Text('Light Mode', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                      onTap: () {
                        _showInfoDialog(context, 'Theme Preferences', 'System light mode is enforced by corporate design system.');
                      },
                    ),
                    _buildSettingTile(
                      icon: Icons.language_rounded,
                      title: 'Language',
                      subtitle: 'Display language preference',
                      trailing: const Text('English (US)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                      onTap: () {
                        _showInfoDialog(context, 'Language Settings', 'Current locale: English (US). Additional localization packs are coming soon.');
                      },
                      showDivider: false,
                    ),
                  ]),
                  const SizedBox(height: AppSpacing.section),

                  // 4. ABOUT GROUP
                  const AppSectionHeader(title: 'ABOUT', isEyebrow: true),
                  const SizedBox(height: AppSpacing.compact),
                  _buildGroupedSection([
                    _buildSettingTile(
                      icon: Icons.info_outline_rounded,
                      title: 'App Version',
                      subtitle: 'Build release version',
                      trailing: const Text('WorkforceOS v1.0.0', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                      onTap: null,
                    ),
                    _buildSettingTile(
                      icon: Icons.privacy_tip_outlined,
                      title: 'Privacy',
                      subtitle: 'Data protection & privacy notice',
                      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                      onTap: () {
                        _showInfoDialog(context, 'Privacy Policy', 'WorkforceOS protects enterprise employee data in accordance with statutory privacy regulations.');
                      },
                    ),
                    _buildSettingTile(
                      icon: Icons.gavel_rounded,
                      title: 'Terms',
                      subtitle: 'Terms of service & end-user agreement',
                      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                      onTap: () {
                        _showInfoDialog(context, 'Terms of Service', 'Use of this application is subject to corporate IT guidelines.');
                      },
                      showDivider: false,
                    ),
                  ]),
                  const SizedBox(height: AppSpacing.section),

                  // 5. DEVELOPMENT GROUP (ONLY SHOW WHEN APPROPRIATE)
                  if (isDevMode) ...[
                    const AppSectionHeader(title: 'DEVELOPMENT', isEyebrow: true),
                    const SizedBox(height: AppSpacing.compact),
                    _buildGroupedSection([
                      _buildSettingTile(
                        icon: Icons.developer_mode_rounded,
                        title: 'Test Role Context',
                        subtitle: '${activeAccount.name} (${activeAccount.roleLabel})',
                        trailing: const Text('Switch', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
                        onTap: () => AccountRoleSwitcherBottomSheet.show(context),
                      ),
                      _buildSettingTile(
                        icon: Icons.data_array_rounded,
                        title: 'Mock Mode',
                        subtitle: 'Local repository mock data',
                        trailing: const Text('Enabled', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
                        onTap: null,
                        showDivider: false,
                      ),
                    ]),
                    const SizedBox(height: AppSpacing.section),
                  ],

                  // 6. VISUALLY SEPARATE DESTRUCTIVE SIGN OUT ACTION
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    child: AppButton(
                      text: 'Sign Out Session',
                      icon: Icons.logout_rounded,
                      variant: AppButtonVariant.danger, // Red destructive styling
                      onPressed: () async {
                        await ref.read(authNotifierProvider.notifier).logout();
                        if (context.mounted) {
                          context.go(RouteNames.login);
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.major),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- GROUPED SECTION CONTAINER (WHITE BACKGROUND, NO INDIVIDUAL CARDS) ---
  Widget _buildGroupedSection(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite, // White background
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: children,
      ),
    );
  }

  // --- SETTING LIST ROW TILE ---
  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget? trailing,
    required VoidCallback? onTap,
    bool showDivider = true,
  }) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primarySurface, // Neutral / Forest icon box
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColors.primary, size: 18),
          ),
          title: Text(title, style: AppTextStyles.cardTitle.copyWith(fontSize: 14)),
          subtitle: Text(subtitle, style: AppTextStyles.bodySmall),
          trailing: trailing,
        ),
        if (showDivider)
          const Divider(height: 1, thickness: 0.5, indent: 56, endIndent: 16, color: AppColors.borderLight),
      ],
    );
  }

  void _showInfoDialog(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title, style: AppTextStyles.titleMedium),
        content: Text(message, style: AppTextStyles.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
