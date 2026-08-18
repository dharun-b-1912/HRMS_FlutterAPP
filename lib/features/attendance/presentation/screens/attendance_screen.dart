import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/core/theme/status_color_mapper.dart';
import 'package:hrms_app/core/widgets/app_app_bar.dart';
import 'package:hrms_app/core/widgets/app_button.dart';
import 'package:hrms_app/core/widgets/app_card.dart';
import 'package:hrms_app/core/widgets/app_error_state.dart';
import 'package:hrms_app/core/widgets/app_section_header.dart';
import 'package:hrms_app/core/widgets/app_status_badge.dart';
import 'package:hrms_app/core/widgets/app_text_field.dart';
import 'package:hrms_app/features/attendance/domain/models/attendance_record_model.dart';
import 'package:hrms_app/features/attendance/presentation/providers/attendance_provider.dart';

class AttendanceScreen extends ConsumerStatefulWidget {
  const AttendanceScreen({super.key});

  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen> {
  int _selectedTabIndex = 0; // 0: Today & Logs, 1: Calendar, 2: Corrections
  DateTime _selectedMonth = DateTime.now();
  DateTime? _selectedCalendarDate;

  @override
  Widget build(BuildContext context) {
    final todayAsync = ref.watch(todayAttendanceProvider);
    final historyAsync = ref.watch(attendanceHistoryProvider(_selectedMonth));
    final correctionsAsync = ref.watch(correctionRequestsProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppAppBar(
        title: 'Attendance',
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month_outlined, color: AppColors.textPrimary, size: 20),
            tooltip: 'Filter / Month',
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.add_task_rounded, color: AppColors.primary, size: 20),
            tooltip: 'Request Correction',
            onPressed: () => _showCorrectionBottomSheet(context),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(todayAttendanceProvider);
            ref.invalidate(attendanceHistoryProvider(_selectedMonth));
            ref.invalidate(attendanceSummaryProvider(_selectedMonth));
            ref.invalidate(correctionRequestsProvider);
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
                    // 1. Segmented Navigation Bar (Day | Week | Month)
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.secondaryBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          _SegmentTab(
                            title: 'Day',
                            isSelected: _selectedTabIndex == 0,
                            onTap: () => setState(() => _selectedTabIndex = 0),
                          ),
                          _SegmentTab(
                            title: 'Week',
                            isSelected: _selectedTabIndex == 1,
                            onTap: () => setState(() => _selectedTabIndex = 1),
                          ),
                          _SegmentTab(
                            title: 'Month',
                            isSelected: _selectedTabIndex == 2,
                            onTap: () => setState(() => _selectedTabIndex = 2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // 2. Date Navigation Row (< Monday, 17 August 2026 >)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.chevron_left_rounded, size: 20, color: AppColors.textPrimary),
                          onPressed: () {},
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          'Monday, 17 August 2026',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          icon: const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.textPrimary),
                          onPressed: () {},
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // 2. Tab Content View
                    if (_selectedTabIndex == 0) ...[
                      // TAB 1: Day (Today's Attendance & Timeline)
                      todayAsync.when(
                        loading: () => const _AttendanceCardSkeleton(),
                        error: (err, stack) => AppErrorState(
                          message: 'Failed to load attendance: $err',
                          onRetry: () => ref.invalidate(todayAttendanceProvider),
                        ),
                        data: (today) => _buildTodayAttendanceSection(context, ref, today),
                      ),
                      const SizedBox(height: AppSpacing.section),

                      // Today's Timeline Section
                      const AppSectionHeader(title: "Today's Timeline", isEyebrow: false),
                      const SizedBox(height: AppSpacing.compact),
                      _buildTodayTimelineCard(),
                      const SizedBox(height: AppSpacing.section),
                    ] else if (_selectedTabIndex == 1) ...[
                      // TAB 2: Calendar View
                      historyAsync.when(
                        loading: () => const _AttendanceCardSkeleton(),
                        error: (err, stack) => AppErrorState(message: err.toString()),
                        data: (records) => _buildCalendarView(records),
                      ),
                    ] else ...[
                      // TAB 3: Corrections Workflow
                      correctionsAsync.when(
                        loading: () => const _AttendanceHistorySkeleton(),
                        error: (err, stack) => AppErrorState(message: err.toString()),
                        data: (corrections) => _buildCorrectionsView(context, corrections),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- TAB 1: TODAY'S ATTENDANCE PRIMARY SECTION ---
  Widget _buildTodayAttendanceSection(BuildContext context, WidgetRef ref, AttendanceRecordModel today) {
    final isCheckedIn = today.checkInTime != null;
    final isCheckedOut = today.checkOutTime != null;
    final checkInTime = today.checkInTime ?? '08:56 AM';
    final workingHours = today.workingHours.isNotEmpty ? today.workingHours : '04:32:18';

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Date & Status Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Monday, 17 August 2026',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: AppColors.primarySurface,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            checkInTime,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            isCheckedIn ? (isCheckedOut ? 'Checked Out' : 'Checked In') : 'Not Checked In',
                            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              AppStatusBadge.attendance(today.status),
            ],
          ),
          const SizedBox(height: 16),

          // Working Status Row: Strong tabular typography
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          isCheckedIn ? (isCheckedOut ? 'Completed' : 'Working') : 'Shift Offline',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Since $checkInTime',
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('Working hours', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                    const SizedBox(height: 2),
                    Text(
                      workingHours,
                      style: AppTextStyles.tabularNumber.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Primary CTA Button
          if (!isCheckedIn)
            AppButton(
              text: 'Check In',
              variant: AppButtonVariant.primary,
              icon: Icons.login_rounded,
              onPressed: () async {
                await ref.read(attendanceRepositoryProvider).checkIn();
                ref.invalidate(todayAttendanceProvider);
                ref.invalidate(attendanceHistoryProvider(_selectedMonth));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Checked in successfully ✓'), backgroundColor: AppColors.primary),
                  );
                }
              },
            )
          else if (!isCheckedOut)
            AppButton(
              text: 'Check Out',
              variant: AppButtonVariant.primary,
              icon: Icons.logout_rounded,
              onPressed: () async {
                await ref.read(attendanceRepositoryProvider).checkOut();
                ref.invalidate(todayAttendanceProvider);
                ref.invalidate(attendanceHistoryProvider(_selectedMonth));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Checked out successfully ✓'), backgroundColor: AppColors.primary),
                  );
                }
              },
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Shift Completed Today ✓',
                style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }

  // --- VERTICAL TIMELINE WIDGET ---
  Widget _buildTodayTimelineCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          _TimelineRow(title: 'Checked In', time: '08:56 AM', isCompleted: true, isLast: false),
          _TimelineRow(title: 'Break Start', time: '12:45 PM', isCompleted: true, isLast: false),
          _TimelineRow(title: 'Break End', time: '01:15 PM', isCompleted: true, isLast: false),
          _TimelineRow(title: 'Check Out', time: '--:--', isCompleted: false, isLast: true),
        ],
      ),
    );
  }

  // --- TAB 2: CALENDAR VIEW ---
  Widget _buildCalendarView(List<AttendanceRecordModel> records) {
    final now = DateTime.now();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left_rounded, size: 20),
                      onPressed: () {
                        setState(() {
                          _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
                        });
                      },
                    ),
                    Text(
                      '${_getMonthName(_selectedMonth.month)} ${_selectedMonth.year}',
                      style: AppTextStyles.titleMedium,
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right_rounded, size: 20),
                      onPressed: () {
                        setState(() {
                          _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
                        });
                      },
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, thickness: 0.5, color: AppColors.borderLight),
              const SizedBox(height: 12),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: const [
                    Text('M', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
                    Text('T', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
                    Text('W', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
                    Text('T', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
                    Text('F', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
                    Text('S', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
                    Text('S', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              Padding(
                padding: const EdgeInsets.all(8.0),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: 31,
                  itemBuilder: (context, index) {
                    final dayNum = index + 1;
                    final dayDate = DateTime(_selectedMonth.year, _selectedMonth.month, dayNum);
                    final isToday = dayDate.year == now.year && dayDate.month == now.month && dayDate.day == now.day;
                    final isSelected = _selectedCalendarDate?.day == dayNum && _selectedCalendarDate?.month == _selectedMonth.month;

                    final record = records.firstWhere(
                      (r) => r.date.day == dayNum && r.date.month == _selectedMonth.month,
                      orElse: () => AttendanceRecordModel(
                        id: 'dummy',
                        date: dayDate,
                        workingHours: '0h',
                        status: dayDate.weekday >= 6 ? AttendanceStatus.weeklyOff : AttendanceStatus.present,
                      ),
                    );

                    final isOffDay = record.status == AttendanceStatus.weeklyOff || record.status == AttendanceStatus.holiday;
                    final statusColor = colorForAttendanceStatus(record.status);

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedCalendarDate = dayDate;
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: isOffDay ? Colors.transparent : statusColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: isToday
                              ? Border.all(color: AppColors.primary, width: 2)
                              : (isSelected ? Border.all(color: AppColors.textPrimary, width: 1.5) : null),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$dayNum',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isToday || isSelected ? FontWeight.bold : FontWeight.w600,
                                color: isOffDay ? AppColors.textSecondary : (isToday ? AppColors.primary : AppColors.textPrimary),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Container(
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                color: isOffDay ? AppColors.borderDark.withValues(alpha: 0.3) : statusColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),

              Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _LegendChip(label: 'Present', color: colorForAttendanceStatus(AttendanceStatus.present)),
                      const SizedBox(width: 8),
                      _LegendChip(label: 'Late', color: colorForAttendanceStatus(AttendanceStatus.late)),
                      const SizedBox(width: 8),
                      _LegendChip(label: 'On Leave', color: colorForAttendanceStatus(AttendanceStatus.onLeave)),
                      const SizedBox(width: 8),
                      _LegendChip(label: 'Absent', color: colorForAttendanceStatus(AttendanceStatus.absent)),
                      const SizedBox(width: 8),
                      _LegendChip(label: 'Weekend/Off', color: colorForAttendanceStatus(AttendanceStatus.weeklyOff)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        if (_selectedCalendarDate != null) ...[
          const AppSectionHeader(title: 'Selected Day Details', isEyebrow: true),
          const SizedBox(height: 8),
          AppCard(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.event_available_rounded, color: AppColors.primary, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${_selectedCalendarDate!.day} ${_getMonthName(_selectedCalendarDate!.month)} ${_selectedCalendarDate!.year}', style: AppTextStyles.cardTitle),
                      const SizedBox(height: 2),
                      Text('Shift: General Shift (09:00 AM - 06:00 PM)', style: AppTextStyles.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  // --- TAB 3: CORRECTIONS ---
  Widget _buildCorrectionsView(BuildContext context, List<AttendanceCorrectionRequest> corrections) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline_rounded, color: AppColors.primary, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Forgot to check in or logged incorrect hours? Submit a correction request for manager approval.',
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Submitted Requests (${corrections.length})', style: AppTextStyles.sectionHeading),
            AppButton(
              text: 'New Request',
              icon: Icons.add,
              height: 36,
              onPressed: () => _showCorrectionBottomSheet(context),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (corrections.isEmpty)
          const AppCard(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Text('No attendance correction requests submitted.'),
              ),
            ),
          )
        else
          ...corrections.map((req) {
            final dateStr = '${req.date.day}/${req.date.month}/${req.date.year}';
            Color statusColor;
            switch (req.status) {
              case CorrectionStatus.pending:
                statusColor = AppColors.warning;
                break;
              case CorrectionStatus.approved:
                statusColor = AppColors.success;
                break;
              case CorrectionStatus.rejected:
                statusColor = AppColors.error;
                break;
            }

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(req.correctionType, style: AppTextStyles.cardTitle),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            req.status.displayName,
                            style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('Date: $dateStr • In: ${req.requestedCheckIn} | Out: ${req.requestedCheckOut}', style: AppTextStyles.bodySmall),
                    const SizedBox(height: 4),
                    Text('Reason: "${req.reason}"', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  // --- CORRECTION BOTTOM SHEET MODAL ---
  void _showCorrectionBottomSheet(BuildContext context) {
    final reasonController = TextEditingController();
    final checkInController = TextEditingController(text: '09:00 AM');
    final checkOutController = TextEditingController(text: '06:00 PM');
    String correctionType = 'Forgot Check In';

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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Request Attendance Correction', style: AppTextStyles.titleLarge),
              const SizedBox(height: 4),
              Text('Submit missed punch details for supervisor approval.', style: AppTextStyles.bodySmall),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: correctionType,
                decoration: const InputDecoration(labelText: 'Correction Reason Type'),
                items: const [
                  DropdownMenuItem(value: 'Forgot Check In', child: Text('Forgot Check In')),
                  DropdownMenuItem(value: 'Forgot Check Out', child: Text('Forgot Check Out')),
                  DropdownMenuItem(value: 'Incorrect Timing', child: Text('Incorrect Timing')),
                ],
                onChanged: (val) {
                  if (val != null) correctionType = val;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Requested In',
                      controller: checkInController,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      label: 'Requested Out',
                      controller: checkOutController,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Reason for Missed Punch',
                hint: 'Explain why attendance was missed...',
                controller: reasonController,
              ),
              const SizedBox(height: 20),
              AppButton(
                text: 'Submit Request',
                onPressed: () async {
                  if (reasonController.text.trim().isEmpty) return;

                  final newRequest = AttendanceCorrectionRequest(
                    id: 'cr_${DateTime.now().millisecondsSinceEpoch}',
                    date: DateTime.now().subtract(const Duration(days: 1)),
                    correctionType: correctionType,
                    requestedCheckIn: checkInController.text,
                    requestedCheckOut: checkOutController.text,
                    reason: reasonController.text.trim(),
                    status: CorrectionStatus.pending,
                    submittedDate: DateTime.now(),
                  );

                  await ref.read(attendanceRepositoryProvider).submitCorrectionRequest(newRequest);
                  ref.invalidate(correctionRequestsProvider);

                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Correction request submitted ✓'), backgroundColor: AppColors.primary),
                    );
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }
}

class _TimelineRow extends StatelessWidget {
  final String title;
  final String time;
  final bool isCompleted;
  final bool isLast;

  const _TimelineRow({
    required this.title,
    required this.time,
    required this.isCompleted,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final dotColor = isCompleted ? AppColors.primary : AppColors.textMuted;
    final lineColor = isCompleted ? AppColors.primary : AppColors.borderLight;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 36,
                color: lineColor,
              ),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isCompleted ? FontWeight.bold : FontWeight.w500,
                    color: isCompleted ? AppColors.textPrimary : AppColors.textSecondary,
                  ),
                ),
                Text(
                  time,
                  style: AppTextStyles.tabularNumber.copyWith(
                    fontSize: 12,
                    fontWeight: isCompleted ? FontWeight.bold : FontWeight.w400,
                    color: isCompleted ? AppColors.primary : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LegendChip extends StatelessWidget {
  final String label;
  final Color color;

  const _LegendChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
      ],
    );
  }
}

class _SegmentTab extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _SegmentTab({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}



class _AttendanceCardSkeleton extends StatelessWidget {
  const _AttendanceCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 160,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}

class _AttendanceHistorySkeleton extends StatelessWidget {
  const _AttendanceHistorySkeleton();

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
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderLight),
          ),
        ),
      ),
    );
  }
}
