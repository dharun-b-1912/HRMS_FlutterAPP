import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/core/widgets/app_button.dart';
import 'package:hrms_app/core/widgets/app_card.dart';

class AnnouncementsComposerScreen extends StatefulWidget {
  const AnnouncementsComposerScreen({super.key});

  @override
  State<AnnouncementsComposerScreen> createState() => _AnnouncementsComposerScreenState();
}

class _AnnouncementsComposerScreenState extends State<AnnouncementsComposerScreen> {
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  String _selectedAudience = 'All Employees';
  bool _isHighPriority = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: Text('Post Announcement', style: AppTextStyles.pageTitle.copyWith(fontSize: 18)),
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
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Compose Broadcast', style: AppTextStyles.cardTitle),
                  const SizedBox(height: 4),
                  Text('Publish company-wide news or departmental alerts', style: AppTextStyles.bodySmall),
                  const SizedBox(height: 16),

                  // Audience Selector
                  const Text('Target Audience', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedAudience,
                    items: const [
                      DropdownMenuItem(value: 'All Employees', child: Text('All Employees')),
                      DropdownMenuItem(value: 'Engineering', child: Text('Engineering Team')),
                      DropdownMenuItem(value: 'Design', child: Text('Design Team')),
                      DropdownMenuItem(value: 'Management', child: Text('Managers & Leads')),
                    ],
                    onChanged: (val) => setState(() => _selectedAudience = val!),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.scaffoldBg,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Title Field
                  const Text('Announcement Title', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      hintText: 'e.g. Q3 Townhall Meeting & Policy Updates',
                      filled: true,
                      fillColor: AppColors.scaffoldBg,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Message Body Field
                  const Text('Message Content', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _messageController,
                    maxLines: 5,
                    decoration: InputDecoration(
                      hintText: 'Enter complete announcement message here...',
                      filled: true,
                      fillColor: AppColors.scaffoldBg,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Priority Switch
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Mark as High Priority', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      Switch(
                        value: _isHighPriority,
                        activeTrackColor: AppColors.primary,
                        onChanged: (val) => setState(() => _isHighPriority = val),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Publish Action Button
                  AppButton(
                    text: 'Broadcast Announcement',
                    icon: Icons.send_rounded,
                    variant: AppButtonVariant.primary,
                    shape: AppButtonShape.pill,
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Announcement broadcasted successfully!')),
                      );
                      context.pop();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
