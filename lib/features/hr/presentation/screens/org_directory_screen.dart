import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/core/widgets/app_avatar.dart';
import 'package:hrms_app/core/widgets/app_card.dart';
import 'package:hrms_app/core/widgets/app_status_badge.dart';
import 'package:hrms_app/features/attendance/domain/models/attendance_record_model.dart';

class OrgDirectoryScreen extends StatefulWidget {
  const OrgDirectoryScreen({super.key});

  @override
  State<OrgDirectoryScreen> createState() => _OrgDirectoryScreenState();
}

class _OrgDirectoryScreenState extends State<OrgDirectoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  static const List<Map<String, dynamic>> _mockDirectory = [
    {'name': 'Arun Sharma', 'role': 'Senior Product Engineer', 'dept': 'Engineering', 'status': AttendanceStatus.present},
    {'name': 'Priya Patel', 'role': 'Lead Product Designer', 'dept': 'Design', 'status': AttendanceStatus.present},
    {'name': 'Rajesh Kumar', 'role': 'Engineering Manager', 'dept': 'Engineering', 'status': AttendanceStatus.onLeave},
    {'name': 'Sneha Reddy', 'role': 'HR Director', 'dept': 'Human Resources', 'status': AttendanceStatus.present},
    {'name': 'Vikram Malhotra', 'role': 'VP of Operations', 'dept': 'Executive', 'status': AttendanceStatus.present},
    {'name': 'Meera Nair', 'role': 'Product Designer', 'dept': 'Design', 'status': AttendanceStatus.present},
    {'name': 'Varun Rao', 'role': 'Full Stack Developer', 'dept': 'Engineering', 'status': AttendanceStatus.present},
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = _mockDirectory.where((emp) {
      final query = _searchQuery.toLowerCase();
      final name = (emp['name'] as String).toLowerCase();
      final role = (emp['role'] as String).toLowerCase();
      final dept = (emp['dept'] as String).toLowerCase();
      return name.contains(query) || role.contains(query) || dept.contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: Text('Org Directory', style: AppTextStyles.pageTitle.copyWith(fontSize: 18)),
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
                // Search Bar
                TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  decoration: InputDecoration(
                    hintText: 'Search by name, role, department...',
                    prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSecondary),
                    filled: true,
                    fillColor: AppColors.surfaceWhite,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.borderLight),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.borderLight),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Employee Count Summary
                Text(
                  '${filtered.length} Employee(s) Found',
                  style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),

                // Employee List
                ...filtered.map((emp) {
                  final name = emp['name'] as String;
                  final role = emp['role'] as String;
                  final dept = emp['dept'] as String;
                  final status = emp['status'] as AttendanceStatus;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: AppCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      child: Row(
                        children: [
                          AppAvatar(initials: name[0], radius: 18),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(name, style: AppTextStyles.cardTitle),
                                Text(
                                  '$role • $dept',
                                  style: AppTextStyles.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          AppStatusBadge.attendance(status),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
