import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/core/widgets/app_card.dart';
import 'package:hrms_app/core/widgets/app_section_header.dart';

class OrgOverviewScreen extends StatelessWidget {
  const OrgOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: Text('Org Overview', style: AppTextStyles.pageTitle.copyWith(fontSize: 18)),
        backgroundColor: AppColors.surfaceWhite,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero Card (Intentional Brand Exception)
                AppCard(
                  isHero: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('Joy Corporate Solutions', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      SizedBox(height: 4),
                      Text('Enterprise HR Analytics & Headcount', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _StatBox(title: 'Total Active', value: '148'),
                          _StatBox(title: 'Present Today', value: '139 (94%)'),
                          _StatBox(title: 'On Leave', value: '6 (4%)'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Department Breakdown
                const AppSectionHeader(title: 'Department Headcount Breakdown', isEyebrow: true),
                const SizedBox(height: 8),
                const AppCard(
                  child: Column(
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text('Engineering & DevOps', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                        subtitle: Text('52 Employees • 96% Present', style: TextStyle(fontSize: 11)),
                        trailing: Text('35%', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                      ),
                      Divider(height: 1, thickness: 0.5, color: AppColors.borderLight),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text('Product & UX Design', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                        subtitle: Text('24 Employees • 92% Present', style: TextStyle(fontSize: 11)),
                        trailing: Text('16%', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                      ),
                      Divider(height: 1, thickness: 0.5, color: AppColors.borderLight),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text('Sales & Business Operations', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                        subtitle: Text('40 Employees • 95% Present', style: TextStyle(fontSize: 11)),
                        trailing: Text('27%', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                      ),
                      Divider(height: 1, thickness: 0.5, color: AppColors.borderLight),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text('Human Resources & Admin', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                        subtitle: Text('12 Employees • 100% Present', style: TextStyle(fontSize: 11)),
                        trailing: Text('8%', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Key Retention & Gender Ratio
                const AppSectionHeader(title: 'Workforce Composition', isEyebrow: true),
                const SizedBox(height: 8),
                Row(
                  children: const [
                    Expanded(
                      child: AppCard(
                        child: Column(
                          children: [
                            Icon(Icons.trending_up_rounded, color: AppColors.statusGreen, size: 22),
                            SizedBox(height: 6),
                            Text('96.2%', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.statusGreen)),
                            Text('Annual Retention', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: AppCard(
                        child: Column(
                          children: [
                            Icon(Icons.pie_chart_outline_rounded, color: AppColors.statusBlue, size: 22),
                            SizedBox(height: 6),
                            Text('44% / 56%', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.statusBlue)),
                            Text('Gender Diversity', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String title;
  final String value;

  const _StatBox({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
        Text(title, style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ],
    );
  }
}
