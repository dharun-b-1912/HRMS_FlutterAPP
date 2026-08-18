import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/core/widgets/app_app_bar.dart';
import 'package:hrms_app/core/widgets/app_button.dart';
import 'package:hrms_app/core/widgets/app_card.dart';
import 'package:hrms_app/core/widgets/app_chip.dart';
import 'package:hrms_app/core/widgets/app_error_state.dart';
import 'package:hrms_app/core/widgets/app_status_badge.dart';
import 'package:hrms_app/core/widgets/app_text_field.dart';
import 'package:hrms_app/features/leave/domain/models/leave_request_model.dart';
import 'package:hrms_app/features/leave/presentation/providers/leave_provider.dart';

class LeaveScreen extends ConsumerStatefulWidget {
  const LeaveScreen({super.key});

  @override
  ConsumerState<LeaveScreen> createState() => _LeaveScreenState();
}

class _LeaveScreenState extends ConsumerState<LeaveScreen> {
  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final requestsAsync = ref.watch(leaveRequestsProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppAppBar(
        title: 'Leave Requests',
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded, color: AppColors.textPrimary, size: 20),
            tooltip: 'Filter Requests',
            onPressed: () {},
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showApplyLeaveModal(context, ref),
        backgroundColor: AppColors.primary,
        elevation: 3,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Apply for Leave', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(leaveBalancesProvider);
            ref.invalidate(leaveRequestsProvider);
            ref.invalidate(pendingLeaveRequestsProvider);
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
                    // 1. Filter Chips (All | Pending | Approved | Rejected)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: ['All', 'Pending', 'Approved', 'Rejected'].map((filter) {
                          final isSelected = _selectedFilter == filter;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: AppChip(
                              label: filter,
                              isSelected: isSelected,
                              onTap: () {
                                setState(() {
                                  _selectedFilter = filter;
                                });
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // 2. Leave Requests List
                    requestsAsync.when(
                      loading: () => const _LeaveHistorySkeleton(),
                      error: (err, stack) => AppErrorState(
                        message: 'Failed to load leave requests: $err',
                        onRetry: () => ref.invalidate(leaveRequestsProvider),
                      ),
                      data: (requests) {
                        final filtered = _selectedFilter == 'All'
                            ? requests
                            : requests.where((r) => r.status.name.toLowerCase() == _selectedFilter.toLowerCase()).toList();
                        return _buildHistoryList(context, filtered);
                      },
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



  String _getMonthShort(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    if (month >= 1 && month <= 12) return months[month - 1];
    return 'Aug';
  }

  // --- LEAVE APPLICATIONS HISTORY LIST ---
  Widget _buildHistoryList(BuildContext context, List<LeaveRequestModel> requests) {
    if (requests.isEmpty) {
      return const AppCard(
        padding: EdgeInsets.all(24),
        child: Center(
          child: Text('No leave history found.'),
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
          final leave = entry.value;
          final monthStr = _getMonthShort(leave.startDate.month);
          final dayStr = leave.daysCount > 1
              ? '${leave.startDate.day}-${leave.endDate.day}'
              : '${leave.startDate.day}';
          final dateRangeText = leave.daysCount > 1
              ? '${leave.startDate.day} – ${leave.endDate.day} ${_getMonthShort(leave.endDate.month)} ${leave.endDate.year} (${leave.daysCount.toInt()} days)'
              : '${leave.startDate.day} ${_getMonthShort(leave.startDate.month)} ${leave.startDate.year} (1 day)';
          final isLast = index == requests.length - 1;

          return Column(
            children: [
              InkWell(
                onTap: () => _showLeaveDetailsModal(context, leave),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Date Badge Box (e.g. AUG / 18)
                      Container(
                        width: 52,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.secondaryBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              monthStr.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              dayStr,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Content Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  leave.leaveType,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                AppStatusBadge.leave(leave.status),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              dateRangeText,
                              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              leave.reason,
                              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 20),
                    ],
                  ),
                ),
              ),
              if (!isLast) const Divider(height: 1, thickness: 0.5, color: AppColors.borderLight),
            ],
          );
        }).toList(),
      ),
    );
  }



  // --- DETAILS MODAL ---
  void _showLeaveDetailsModal(BuildContext context, LeaveRequestModel leave) {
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
                Text('Leave Application Details', style: AppTextStyles.titleLarge),
                AppStatusBadge.leave(leave.status),
              ],
            ),
            const Divider(height: 20, thickness: 0.5, color: AppColors.borderLight),
            _DetailTile(label: 'Leave Type', value: leave.leaveType),
            _DetailTile(label: 'Day Type', value: leave.dayType.displayName),
            if (leave.halfDayPeriod != null) _DetailTile(label: 'Half Day Period', value: leave.halfDayPeriod!.displayName),
            _DetailTile(label: 'Duration', value: '${leave.daysCount} Day(s)'),
            _DetailTile(label: 'Start Date', value: '${leave.startDate.day}/${leave.startDate.month}/${leave.startDate.year}'),
            _DetailTile(label: 'End Date', value: '${leave.endDate.day}/${leave.endDate.month}/${leave.endDate.year}'),
            _DetailTile(label: 'Reason', value: leave.reason),
            if (leave.attachmentPath != null) _DetailTile(label: 'Attachment', value: leave.attachmentPath!),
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

  // --- APPLY LEAVE MODAL ---
  void _showApplyLeaveModal(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceWhite,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => _ApplyLeaveFormBottomSheet(ref: ref),
    );
  }
}

class _ApplyLeaveFormBottomSheet extends StatefulWidget {
  final WidgetRef ref;

  const _ApplyLeaveFormBottomSheet({required this.ref});

  @override
  State<_ApplyLeaveFormBottomSheet> createState() => _ApplyLeaveFormBottomSheetState();
}

class _ApplyLeaveFormBottomSheetState extends State<_ApplyLeaveFormBottomSheet> {
  final _reasonController = TextEditingController();
  DateTime _startDate = DateTime.now().add(const Duration(days: 1));
  DateTime _endDate = DateTime.now().add(const Duration(days: 1));
  LeaveDayType _dayType = LeaveDayType.fullDay;
  HalfDayPeriod _halfDayPeriod = HalfDayPeriod.firstHalf;
  String? _selectedLeaveTypeId;
  String? _selectedLeaveTypeName;
  String? _attachmentName;
  bool _isSubmitting = false;

  double get _calculatedDays {
    if (_dayType == LeaveDayType.halfDay) return 0.5;
    final diff = _endDate.difference(_startDate).inDays + 1;
    return diff > 0 ? diff.toDouble() : 1.0;
  }

  @override
  Widget build(BuildContext context) {
    final typesAsync = widget.ref.watch(leaveTypesProvider);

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
            Text('Apply For Leave', style: AppTextStyles.titleLarge),
            const SizedBox(height: 2),
            Text('Submit request to supervisor for approval.', style: AppTextStyles.bodySmall),
            const SizedBox(height: 16),

            // Leave Type Dropdown
            typesAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (err, stack) => Text('Error loading types: $err', style: AppTextStyles.bodySmall),
              data: (types) {
                if (_selectedLeaveTypeId == null && types.isNotEmpty) {
                  _selectedLeaveTypeId = types.first.id;
                  _selectedLeaveTypeName = types.first.name;
                }

                return DropdownButtonFormField<String>(
                  initialValue: _selectedLeaveTypeId,
                  decoration: const InputDecoration(labelText: 'Select Leave Type'),
                  items: types.map((t) => DropdownMenuItem(value: t.id, child: Text(t.name))).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedLeaveTypeId = val;
                      final found = types.firstWhere((t) => t.id == val);
                      _selectedLeaveTypeName = found.name;
                    });
                  },
                );
              },
            ),
            const SizedBox(height: 12),

            // Day Type Toggle
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('Full Day')),
                    selected: _dayType == LeaveDayType.fullDay,
                    onSelected: (sel) {
                      if (sel) setState(() => _dayType = LeaveDayType.fullDay);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('Half Day')),
                    selected: _dayType == LeaveDayType.halfDay,
                    onSelected: (sel) {
                      if (sel) setState(() => _dayType = LeaveDayType.halfDay);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (_dayType == LeaveDayType.halfDay) ...[
              DropdownButtonFormField<HalfDayPeriod>(
                initialValue: _halfDayPeriod,
                decoration: const InputDecoration(labelText: 'Half Day Slot'),
                items: const [
                  DropdownMenuItem(value: HalfDayPeriod.firstHalf, child: Text('First Half (09:00 AM - 01:30 PM)')),
                  DropdownMenuItem(value: HalfDayPeriod.secondHalf, child: Text('Second Half (01:30 PM - 06:00 PM)')),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _halfDayPeriod = val);
                },
              ),
              const SizedBox(height: 12),
            ],

            // Date Pickers
            Row(
              children: [
                Expanded(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Start Date', style: TextStyle(fontSize: 12)),
                    subtitle: Text('${_startDate.day}/${_startDate.month}/${_startDate.year}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    trailing: const Icon(Icons.calendar_today_rounded, size: 18),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _startDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) {
                        setState(() {
                          _startDate = picked;
                          if (_endDate.isBefore(_startDate)) _endDate = _startDate;
                        });
                      }
                    },
                  ),
                ),
                if (_dayType == LeaveDayType.fullDay) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('End Date', style: TextStyle(fontSize: 12)),
                      subtitle: Text('${_endDate.day}/${_endDate.month}/${_endDate.year}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      trailing: const Icon(Icons.calendar_today_rounded, size: 18),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _endDate,
                          firstDate: _startDate,
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (picked != null) {
                          setState(() => _endDate = picked);
                        }
                      },
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),

            // Calculated Duration Indicator
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: AppColors.primarySurface, borderRadius: BorderRadius.circular(8)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Calculated Duration:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                  Text('$_calculatedDays Day(s)', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary)),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Reason Text Field
            AppTextField(
              label: 'Reason for Leave',
              hint: 'Describe reason for leave request...',
              controller: _reasonController,
            ),
            const SizedBox(height: 12),

            // Attachment Option
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        _attachmentName = 'medical_certificate_doc.pdf';
                      });
                    },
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

            // Submit Button
            AppButton(
              text: _isSubmitting ? 'Submitting Request...' : 'Submit Leave Application',
              onPressed: _isSubmitting
                  ? null
                  : () async {
                      if (_reasonController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please enter a reason for leave.')),
                        );
                        return;
                      }

                      setState(() => _isSubmitting = true);

                      final newRequest = LeaveRequestModel(
                        id: 'req_${DateTime.now().millisecondsSinceEpoch}',
                        employeeName: 'Arun Kumar',
                        leaveTypeId: _selectedLeaveTypeId ?? 'lt_casual',
                        leaveType: _selectedLeaveTypeName ?? 'Casual Leave',
                        startDate: _startDate,
                        endDate: _dayType == LeaveDayType.halfDay ? _startDate : _endDate,
                        dayType: _dayType,
                        halfDayPeriod: _dayType == LeaveDayType.halfDay ? _halfDayPeriod : null,
                        daysCount: _calculatedDays,
                        reason: _reasonController.text.trim(),
                        status: LeaveStatus.pending,
                        attachmentPath: _attachmentName,
                      );

                      await widget.ref.read(leaveRepositoryProvider).applyLeave(newRequest);
                      widget.ref.invalidate(leaveRequestsProvider);
                      widget.ref.invalidate(pendingLeaveRequestsProvider);
                      widget.ref.invalidate(leaveBalancesProvider);

                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Leave application submitted successfully ✓'), backgroundColor: AppColors.primary),
                        );
                      }
                    },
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



class _LeaveHistorySkeleton extends StatelessWidget {
  const _LeaveHistorySkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        3,
        (index) => Container(
          margin: const EdgeInsets.only(bottom: 10),
          height: 70,
          decoration: BoxDecoration(
            color: AppColors.surfaceWhite,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderLight),
          ),
        ),
      ),
    );
  }
}
