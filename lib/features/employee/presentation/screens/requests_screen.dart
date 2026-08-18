import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/core/widgets/app_app_bar.dart';
import 'package:hrms_app/core/widgets/app_button.dart';
import 'package:hrms_app/core/widgets/app_card.dart';
import 'package:hrms_app/core/widgets/app_error_state.dart';
import 'package:hrms_app/core/widgets/app_list_tile.dart';
import 'package:hrms_app/core/widgets/app_section_header.dart';
import 'package:hrms_app/core/widgets/app_text_field.dart';
import 'package:hrms_app/features/employee/domain/models/request_category_model.dart';
import 'package:hrms_app/features/employee/domain/models/employee_request_model.dart';
import 'package:hrms_app/features/employee/presentation/providers/request_provider.dart';

class RequestsScreen extends ConsumerWidget {
  const RequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(requestCategoriesProvider);
    final requestsAsync = ref.watch(employeeRequestsProvider);
    final pendingAsync = ref.watch(pendingRequestsProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const AppAppBar(title: 'Requests Portal'),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showSubmitRequestModal(context, ref),
        backgroundColor: AppColors.primary,
        elevation: 3,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('New Request', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(requestCategoriesProvider);
            ref.invalidate(employeeRequestsProvider);
            ref.invalidate(pendingRequestsProvider);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Subtitle Banner
                    const Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.md),
                      child: Text(
                        'Track and submit workplace requests.',
                        style: TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                      ),
                    ),

                    // 1. Quick Requests Categories Grid
                    const AppSectionHeader(title: 'What do you need?', isEyebrow: true),
                    const SizedBox(height: AppSpacing.compact),
                    categoriesAsync.when(
                      loading: () => const _CategoriesSkeleton(),
                      error: (err, stack) => AppErrorState(
                        message: 'Failed to load categories: $err',
                        onRetry: () => ref.invalidate(requestCategoriesProvider),
                      ),
                      data: (categories) => _buildCategoryGrid(context, ref, categories),
                    ),
                    const SizedBox(height: AppSpacing.section),

                    // 2. Pending Requests
                    pendingAsync.when(
                      loading: () => const SizedBox.shrink(),
                      error: (err, stack) => const SizedBox.shrink(),
                      data: (pendingRequests) {
                        if (pendingRequests.isEmpty) return const SizedBox.shrink();
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppSectionHeader(title: 'Pending Requests (${pendingRequests.length})', isEyebrow: true),
                            const SizedBox(height: AppSpacing.compact),
                            ...pendingRequests.map((req) => _buildPendingCard(context, ref, req)),
                            const SizedBox(height: AppSpacing.section),
                          ],
                        );
                      },
                    ),

                    // 3. Request History List
                    const AppSectionHeader(title: 'Request History', isEyebrow: true),
                    const SizedBox(height: AppSpacing.compact),
                    requestsAsync.when(
                      loading: () => const _RequestsHistorySkeleton(),
                      error: (err, stack) => AppErrorState(
                        message: 'Failed to load requests history: $err',
                        onRetry: () => ref.invalidate(employeeRequestsProvider),
                      ),
                      data: (requests) => _buildHistoryList(context, requests),
                    ),
                    const SizedBox(height: 90),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- QUICK REQUESTS CATEGORIES GRID ---
  Widget _buildCategoryGrid(BuildContext context, WidgetRef ref, List<RequestCategoryModel> categories) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.8,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final cat = categories[index];

        return AppCard(
          onTap: () => _showSubmitRequestModal(context, ref, initialType: cat.type),
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(cat.icon, color: AppColors.primary, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      cat.title,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      cat.description,
                      style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- PENDING REQUEST CARD ---
  Widget _buildPendingCard(BuildContext context, WidgetRef ref, EmployeeRequestModel req) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    req.title,
                    style: AppTextStyles.cardTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                _buildStatusBadge(req.status),
              ],
            ),
            const SizedBox(height: 6),
            Text('Type: ${req.requestType.displayName}', style: AppTextStyles.bodySmall.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text('Reason: "${req.description}"', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: AppButton(
                text: 'Cancel Request',
                variant: AppButtonVariant.outline,
                height: 32,
                onPressed: () => _confirmCancelDialog(context, ref, req),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- REQUEST HISTORY LIST ---
  Widget _buildHistoryList(BuildContext context, List<EmployeeRequestModel> requests) {
    if (requests.isEmpty) {
      return const AppCard(
        padding: EdgeInsets.all(24),
        child: Center(
          child: Text('No submitted requests found.'),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: requests.asMap().entries.map((entry) {
          final index = entry.key;
          final req = entry.value;
          final dateStr = '${req.submittedAt.day}/${req.submittedAt.month}/${req.submittedAt.year}';
          final isLast = index == requests.length - 1;

          return Column(
            children: [
              AppListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(_getIconForType(req.requestType), color: AppColors.primary, size: 16),
                ),
                title: req.title,
                subtitle: 'Submitted: $dateStr • ${req.requestType.displayName}',
                trailing: _buildStatusBadge(req.status),
                onTap: () => _showRequestDetailsModal(context, req),
              ),
              if (!isLast) const Divider(height: 1, thickness: 0.5, color: AppColors.borderLight),
            ],
          );
        }).toList(),
      ),
    );
  }

  // --- STATUS BADGE WIDGET ---
  Widget _buildStatusBadge(RequestStatus status) {
    Color color;
    switch (status) {
      case RequestStatus.pending:
        color = AppColors.warning;
        break;
      case RequestStatus.approved:
        color = AppColors.success;
        break;
      case RequestStatus.rejected:
        color = AppColors.error;
        break;
      case RequestStatus.cancelled:
        color = AppColors.textSecondary;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            status.displayName,
            style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  // --- CANCEL CONFIRMATION DIALOG ---
  void _confirmCancelDialog(BuildContext context, WidgetRef ref, EmployeeRequestModel req) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Request?'),
        content: Text('Are you sure you want to cancel "${req.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Keep Request'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(requestRepositoryProvider).cancelRequest(req.id);
              ref.invalidate(employeeRequestsProvider);
              ref.invalidate(pendingRequestsProvider);

              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Request cancelled ✓'), backgroundColor: AppColors.error),
                );
              }
            },
            child: const Text('Cancel Request', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // --- DETAILS MODAL ---
  void _showRequestDetailsModal(BuildContext context, EmployeeRequestModel req) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceWhite,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(req.title, style: AppTextStyles.titleLarge, maxLines: 1, overflow: TextOverflow.ellipsis)),
                _buildStatusBadge(req.status),
              ],
            ),
            const Divider(height: 20, thickness: 0.5, color: AppColors.borderLight),
            _DetailTile(label: 'Category', value: req.requestType.displayName),
            _DetailTile(label: 'Priority', value: req.priority),
            _DetailTile(label: 'Submitted Date', value: '${req.submittedAt.day}/${req.submittedAt.month}/${req.submittedAt.year}'),
            if (req.startDate != null) _DetailTile(label: 'Start Date', value: '${req.startDate!.day}/${req.startDate!.month}/${req.startDate!.year}'),
            if (req.endDate != null) _DetailTile(label: 'End Date', value: '${req.endDate!.day}/${req.endDate!.month}/${req.endDate!.year}'),
            if (req.amount != null) _DetailTile(label: 'Claim Amount', value: '₹${req.amount}'),
            _DetailTile(label: 'Description / Reason', value: req.description),
            if (req.attachmentPath != null) _DetailTile(label: 'Attachment', value: req.attachmentPath!),
            const SizedBox(height: 16),
            AppButton(
              text: 'Close Details',
              variant: AppButtonVariant.outline,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  // --- SUBMIT REQUEST FORM MODAL ---
  void _showSubmitRequestModal(BuildContext context, WidgetRef ref, {RequestType? initialType}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceWhite,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => _SubmitRequestFormBottomSheet(ref: ref, initialType: initialType),
    );
  }

  IconData _getIconForType(RequestType type) {
    switch (type) {
      case RequestType.attendanceRegularization:
        return Icons.access_time_filled_rounded;
      case RequestType.workFromHome:
        return Icons.home_work_rounded;
      case RequestType.hrGeneral:
        return Icons.support_agent_rounded;
      case RequestType.overtime:
        return Icons.av_timer_rounded;
      case RequestType.expense:
        return Icons.payments_rounded;
      case RequestType.travel:
        return Icons.flight_takeoff_rounded;
      case RequestType.document:
        return Icons.article_rounded;
    }
  }
}

class _SubmitRequestFormBottomSheet extends StatefulWidget {
  final WidgetRef ref;
  final RequestType? initialType;

  const _SubmitRequestFormBottomSheet({required this.ref, this.initialType});

  @override
  State<_SubmitRequestFormBottomSheet> createState() => _SubmitRequestFormBottomSheetState();
}

class _SubmitRequestFormBottomSheetState extends State<_SubmitRequestFormBottomSheet> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _amountController = TextEditingController();
  late RequestType _selectedType;
  DateTime _startDate = DateTime.now().add(const Duration(days: 1));
  DateTime _endDate = DateTime.now().add(const Duration(days: 1));
  String? _attachmentName;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType ?? RequestType.workFromHome;
  }

  @override
  Widget build(BuildContext context) {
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
            Text('Submit New Request', style: AppTextStyles.titleLarge),
            const SizedBox(height: 2),
            Text('Submit HR or workplace request for supervisor approval.', style: AppTextStyles.bodySmall),
            const SizedBox(height: 16),

            // Category Selector Dropdown
            DropdownButtonFormField<RequestType>(
              initialValue: _selectedType,
              decoration: const InputDecoration(labelText: 'Request Category'),
              items: RequestType.values.map((t) => DropdownMenuItem(value: t, child: Text(t.displayName))).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedType = val);
              },
            ),
            const SizedBox(height: 12),

            // Title Field
            AppTextField(
              label: 'Request Title / Subject',
              hint: 'e.g. WFH for Client Sprint, Expense Claim',
              controller: _titleController,
            ),
            const SizedBox(height: 12),

            // Category Specific Fields
            if (_selectedType == RequestType.workFromHome || _selectedType == RequestType.travel) ...[
              Row(
                children: [
                  Expanded(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Start Date', style: TextStyle(fontSize: 12)),
                      subtitle: Text('${_startDate.day}/${_startDate.month}/${_startDate.year}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      trailing: const Icon(Icons.calendar_today_rounded, size: 18),
                      onTap: () async {
                        final picked = await showDatePicker(context: context, initialDate: _startDate, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365)));
                        if (picked != null) setState(() => _startDate = picked);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('End Date', style: TextStyle(fontSize: 12)),
                      subtitle: Text('${_endDate.day}/${_endDate.month}/${_endDate.year}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      trailing: const Icon(Icons.calendar_today_rounded, size: 18),
                      onTap: () async {
                        final picked = await showDatePicker(context: context, initialDate: _endDate, firstDate: _startDate, lastDate: DateTime.now().add(const Duration(days: 365)));
                        if (picked != null) setState(() => _endDate = picked);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],

            if (_selectedType == RequestType.expense) ...[
              AppTextField(
                label: 'Claim Amount (₹)',
                hint: 'e.g. 1500',
                keyboardType: TextInputType.number,
                controller: _amountController,
              ),
              const SizedBox(height: 12),
            ],

            // Description / Reason Multiline Text Field
            AppTextField(
              label: 'Detailed Description / Reason',
              hint: 'Provide full details for this request...',
              controller: _descController,
            ),
            const SizedBox(height: 12),

            // Attachment Simulation
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => setState(() => _attachmentName = 'supporting_receipt.pdf'),
                    icon: const Icon(Icons.attach_file_rounded, size: 18),
                    label: Text(_attachmentName ?? 'Attach Document (Optional)', style: const TextStyle(fontSize: 12)),
                  ),
                ),
                if (_attachmentName != null)
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: AppColors.error, size: 18),
                    onPressed: () => setState(() => _attachmentName = null),
                  ),
              ],
            ),
            const SizedBox(height: 20),

            // Action Buttons: Primary (Submit) & Secondary (Cancel)
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: 'Cancel',
                    variant: AppButtonVariant.outline,
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    text: _isSubmitting ? 'Submitting...' : 'Submit Request',
                    variant: AppButtonVariant.primary,
                    onPressed: _isSubmitting
                        ? null
                        : () async {
                            final titleText = _titleController.text.trim();
                            final descText = _descController.text.trim();

                            if (titleText.isEmpty || descText.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please enter a title and description.')),
                              );
                              return;
                            }

                            setState(() => _isSubmitting = true);

                            final newReq = EmployeeRequestModel(
                              id: 'req_${DateTime.now().millisecondsSinceEpoch}',
                              employeeName: 'Arun Kumar',
                              requestType: _selectedType,
                              title: titleText,
                              description: descText,
                              status: RequestStatus.pending,
                              startDate: _startDate,
                              endDate: _endDate,
                              amount: double.tryParse(_amountController.text.trim()),
                              attachmentPath: _attachmentName,
                            );

                            await widget.ref.read(requestRepositoryProvider).submitRequest(newReq);
                            widget.ref.invalidate(employeeRequestsProvider);
                            widget.ref.invalidate(pendingRequestsProvider);

                            if (context.mounted) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Request submitted successfully ✓'), backgroundColor: AppColors.primary),
                              );
                            }
                          },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailTile extends StatelessWidget {
  final String label;
  final String value;

  const _DetailTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(value, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600), textAlign: TextAlign.right),
          ),
        ],
      ),
    );
  }
}

class _CategoriesSkeleton extends StatelessWidget {
  const _CategoriesSkeleton();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.8,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: 4,
      itemBuilder: (context, index) => Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.borderLight),
        ),
      ),
    );
  }
}

class _RequestsHistorySkeleton extends StatelessWidget {
  const _RequestsHistorySkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        3,
        (index) => Container(
          margin: const EdgeInsets.only(bottom: 10),
          height: 60,
          decoration: BoxDecoration(
            color: AppColors.surfaceWhite,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.borderLight),
          ),
        ),
      ),
    );
  }
}
