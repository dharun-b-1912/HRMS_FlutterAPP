import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/core/theme/status_color_mapper.dart';
import 'package:hrms_app/core/widgets/app_button.dart';
import 'package:hrms_app/core/widgets/app_card.dart';
import 'package:hrms_app/core/widgets/app_section_header.dart';
import 'package:hrms_app/core/widgets/app_text_field.dart';
import 'package:hrms_app/core/widgets/avatar_stack.dart';
import 'package:hrms_app/core/widgets/team_scope_selector.dart';
import 'package:hrms_app/features/team/presentation/providers/team_scope_provider.dart';

class TeamTasksScreen extends ConsumerStatefulWidget {
  const TeamTasksScreen({super.key});

  @override
  ConsumerState<TeamTasksScreen> createState() => _TeamTasksScreenState();
}

class _TeamTasksScreenState extends ConsumerState<TeamTasksScreen> {
  final List<Map<String, String>> _tasks = [
    {
      'id': 'task-1',
      'title': 'Complete Supabase REST Migration for ESS Modules',
      'assignee': 'Arun Sharma',
      'dueDate': '28 Feb 2026',
      'status': 'In Progress',
    },
    {
      'id': 'task-2',
      'title': 'Design System Token Audit & Component Polish',
      'assignee': 'Priya Patel',
      'dueDate': '25 Feb 2026',
      'status': 'In Progress',
    },
    {
      'id': 'task-3',
      'title': 'Setup CI/CD Pipeline for Automated Widget Testing',
      'assignee': 'Varun Rao',
      'dueDate': '20 Feb 2026',
      'status': 'To Do',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final activeScope = ref.watch(activeTeamScopeProvider);
    final teamName = activeScope?.name ?? 'Engineering Core Team';

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: Text('Team Tasks & Deliverables', style: AppTextStyles.pageTitle.copyWith(fontSize: 18)),
        backgroundColor: AppColors.surfaceWhite,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12.0),
            child: TeamScopeSelector(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAssignTaskBottomSheet(context),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Assign Task', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Scope: $teamName', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),

                AppSectionHeader(
                  title: 'Assigned Tasks (${_tasks.length})',
                  isEyebrow: true,
                  actionTitle: 'Assign Task',
                  onActionTap: () => _showAssignTaskBottomSheet(context),
                ),
                const SizedBox(height: 8),

                ..._tasks.map((task) {
                  final status = task['status']!;
                  Color statusColor = AppColors.statusOrange;
                  if (status == 'Done') statusColor = AppColors.statusGreen;
                  if (status == 'In Progress') statusColor = AppColors.statusBlue;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: AppCard(
                      accentColor: colorForTaskPriority(status),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(child: Text(task['title']!, style: AppTextStyles.cardTitle)),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: statusColor.withValues(alpha: 0.2), width: 0.5),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      status,
                                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: statusColor),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Assignee: ${task['assignee']!}', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 2),
                                  Text('Due Date: ${task['dueDate']!}', style: AppTextStyles.bodySmall),
                                ],
                              ),
                              AvatarStack(
                                imageUrls: const [null, null, null],
                                initialsList: [task['assignee']![0], 'S', 'V'],
                                radius: 12,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAssignTaskBottomSheet(BuildContext context) {
    final titleController = TextEditingController();
    String selectedAssignee = 'Arun Sharma';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceWhite,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Assign New Task', style: AppTextStyles.titleLarge),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Task Title',
                hint: 'e.g. Audit API gateway endpoints',
                controller: titleController,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selectedAssignee,
                decoration: const InputDecoration(labelText: 'Assignee'),
                items: const [
                  DropdownMenuItem(value: 'Arun Sharma', child: Text('Arun Sharma')),
                  DropdownMenuItem(value: 'Priya Patel', child: Text('Priya Patel')),
                  DropdownMenuItem(value: 'Varun Rao', child: Text('Varun Rao')),
                  DropdownMenuItem(value: 'Meera Nair', child: Text('Meera Nair')),
                ],
                onChanged: (val) {
                  if (val != null) selectedAssignee = val;
                },
              ),
              const SizedBox(height: 20),
              AppButton(
                text: 'Assign Task',
                onPressed: () {
                  if (titleController.text.trim().isEmpty) return;
                  setState(() {
                    _tasks.add({
                      'id': 'task-${DateTime.now().millisecondsSinceEpoch}',
                      'title': titleController.text.trim(),
                      'assignee': selectedAssignee,
                      'dueDate': 'Tomorrow',
                      'status': 'To Do',
                    });
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Task assigned successfully ✓'), backgroundColor: AppColors.primary),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
