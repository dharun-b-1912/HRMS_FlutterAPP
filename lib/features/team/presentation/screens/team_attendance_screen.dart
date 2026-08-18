import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hrms_app/app/router/route_names.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/core/theme/status_color_mapper.dart';
import 'package:hrms_app/core/widgets/app_avatar.dart';
import 'package:hrms_app/core/widgets/app_card.dart';
import 'package:hrms_app/core/widgets/app_section_header.dart';
import 'package:hrms_app/core/widgets/app_status_badge.dart';
import 'package:hrms_app/core/widgets/team_scope_selector.dart';
import 'package:hrms_app/features/attendance/domain/models/attendance_record_model.dart';
import 'package:hrms_app/features/manager/domain/models/team_member_model.dart';
import 'package:hrms_app/features/team/presentation/providers/team_scope_provider.dart';

// --- DATA STRUCTURES FOR TEAM ATTENDANCE ---

class MemberDailyAttendance {
  final TeamMemberModel member;
  final AttendanceStatus status;
  final String? checkInTime;
  final String? checkOutTime;

  const MemberDailyAttendance({
    required this.member,
    required this.status,
    this.checkInTime,
    this.checkOutTime,
  });
}

class TeamDailyHistoryRecord {
  final DateTime date;
  final int totalMembers;
  final int presentCount;
  final int lateCount;
  final int absentCount;
  final int leaveCount;
  final List<MemberDailyAttendance> memberRecords;

  const TeamDailyHistoryRecord({
    required this.date,
    required this.totalMembers,
    required this.presentCount,
    required this.lateCount,
    required this.absentCount,
    required this.leaveCount,
    required this.memberRecords,
  });

  int get attendedCount => presentCount + lateCount;
  double get attendancePercentage => totalMembers > 0 ? (attendedCount / totalMembers) * 100 : 0.0;
}

class TeamAttendanceScreen extends ConsumerStatefulWidget {
  const TeamAttendanceScreen({super.key});

  @override
  ConsumerState<TeamAttendanceScreen> createState() => _TeamAttendanceScreenState();
}

class _TeamAttendanceScreenState extends ConsumerState<TeamAttendanceScreen> {
  int _selectedTabIndex = 0; // 0: Today Roster, 1: Team History
  AttendanceStatus? _selectedStatusFilter; // null means 'All'
  DateTime _selectedHistoryMonth = DateTime(2026, 2, 1);
  bool _isLoading = false;

  // Today's Mock Team Roster
  static final List<MemberDailyAttendance> _todayRoster = [
    MemberDailyAttendance(
      member: TeamMemberModel(
        id: 'tm_1',
        name: 'Rahul Verma',
        employeeId: 'JCS-EMP-208',
        role: 'Frontend Developer',
        department: 'Engineering',
        todayStatus: AttendanceStatus.present,
        employmentStatus: EmploymentStatus.active,
        checkInTime: '09:02 AM',
        joiningDate: DateTime(2023, 3, 15),
        email: 'rahul.v@company.com',
        phone: '+91 98765 43210',
      ),
      status: AttendanceStatus.present,
      checkInTime: '09:02 AM',
    ),
    MemberDailyAttendance(
      member: TeamMemberModel(
        id: 'tm_2',
        name: 'Sneha Patel',
        employeeId: 'JCS-EMP-212',
        role: 'UI/UX Designer',
        department: 'Design',
        todayStatus: AttendanceStatus.present,
        employmentStatus: EmploymentStatus.probation,
        checkInTime: '09:15 AM',
        joiningDate: DateTime(2026, 5, 10),
        email: 'sneha.p@company.com',
        phone: '+91 98765 43211',
      ),
      status: AttendanceStatus.present,
      checkInTime: '09:15 AM',
    ),
    MemberDailyAttendance(
      member: TeamMemberModel(
        id: 'tm_3',
        name: 'Vikram Singh',
        employeeId: 'JCS-EMP-215',
        role: 'Backend Engineer',
        department: 'Engineering',
        todayStatus: AttendanceStatus.onLeave,
        employmentStatus: EmploymentStatus.onLeave,
        checkInTime: '--:--',
        joiningDate: DateTime(2024, 1, 10),
        email: 'vikram.s@company.com',
        phone: '+91 98765 43212',
      ),
      status: AttendanceStatus.onLeave,
      checkInTime: null,
    ),
    MemberDailyAttendance(
      member: TeamMemberModel(
        id: 'tm_4',
        name: 'Ananya Roy',
        employeeId: 'JCS-EMP-220',
        role: 'QA Lead',
        department: 'QA',
        todayStatus: AttendanceStatus.late,
        employmentStatus: EmploymentStatus.active,
        checkInTime: '10:05 AM',
        joiningDate: DateTime(2021, 11, 20),
        email: 'ananya.r@company.com',
        phone: '+91 98765 43213',
      ),
      status: AttendanceStatus.late,
      checkInTime: '10:05 AM',
    ),
    MemberDailyAttendance(
      member: TeamMemberModel(
        id: 'tm_5',
        name: 'Arjun Nair',
        employeeId: 'JCS-EMP-225',
        role: 'Senior System Architect',
        department: 'Engineering',
        todayStatus: AttendanceStatus.present,
        employmentStatus: EmploymentStatus.noticePeriod,
        checkInTime: '08:45 AM',
        joiningDate: DateTime(2020, 6, 1),
        email: 'arjun.n@company.com',
        phone: '+91 98765 43214',
      ),
      status: AttendanceStatus.present,
      checkInTime: '08:45 AM',
    ),
    MemberDailyAttendance(
      member: TeamMemberModel(
        id: 'tm_6',
        name: 'Priya Sharma',
        employeeId: 'JCS-EMP-230',
        role: 'Product Specialist',
        department: 'Product',
        todayStatus: AttendanceStatus.present,
        employmentStatus: EmploymentStatus.active,
        checkInTime: '09:10 AM',
        joiningDate: DateTime(2025, 2, 14),
        email: 'priya.s@company.com',
        phone: '+91 98765 43215',
      ),
      status: AttendanceStatus.present,
      checkInTime: '09:10 AM',
    ),
    MemberDailyAttendance(
      member: TeamMemberModel(
        id: 'tm_7',
        name: 'Karthik N.',
        employeeId: 'JCS-EMP-240',
        role: 'DevOps Engineer',
        department: 'Engineering',
        todayStatus: AttendanceStatus.absent,
        employmentStatus: EmploymentStatus.probation,
        checkInTime: '--:--',
        joiningDate: DateTime(2026, 4, 1),
        email: 'karthik.n@company.com',
        phone: '+91 98765 43216',
      ),
      status: AttendanceStatus.absent,
      checkInTime: null,
    ),
    MemberDailyAttendance(
      member: TeamMemberModel(
        id: 'tm_8',
        name: 'Deepa Subramanian',
        employeeId: 'JCS-EMP-245',
        role: 'Lead Mobile Architect',
        department: 'Engineering',
        todayStatus: AttendanceStatus.present,
        employmentStatus: EmploymentStatus.active,
        checkInTime: '08:50 AM',
        joiningDate: DateTime(2019, 9, 15),
        email: 'deepa.s@company.com',
        phone: '+91 98765 43217',
      ),
      status: AttendanceStatus.present,
      checkInTime: '08:50 AM',
    ),
  ];

  // Multi-Month Team Attendance History Dataset
  List<TeamDailyHistoryRecord> _generateMockHistoryData() {
    final members = _todayRoster.map((r) => r.member).toList();

    return [
      // February 2026
      TeamDailyHistoryRecord(
        date: DateTime(2026, 2, 16),
        totalMembers: 8,
        presentCount: 6,
        lateCount: 1,
        absentCount: 0,
        leaveCount: 1,
        memberRecords: [
          MemberDailyAttendance(member: members[0], status: AttendanceStatus.present, checkInTime: '09:01 AM'),
          MemberDailyAttendance(member: members[1], status: AttendanceStatus.present, checkInTime: '09:10 AM'),
          MemberDailyAttendance(member: members[2], status: AttendanceStatus.onLeave),
          MemberDailyAttendance(member: members[3], status: AttendanceStatus.late, checkInTime: '09:45 AM'),
          MemberDailyAttendance(member: members[4], status: AttendanceStatus.present, checkInTime: '08:50 AM'),
          MemberDailyAttendance(member: members[5], status: AttendanceStatus.present, checkInTime: '09:05 AM'),
          MemberDailyAttendance(member: members[6], status: AttendanceStatus.present, checkInTime: '09:00 AM'),
          MemberDailyAttendance(member: members[7], status: AttendanceStatus.present, checkInTime: '08:55 AM'),
        ],
      ),
      TeamDailyHistoryRecord(
        date: DateTime(2026, 2, 13),
        totalMembers: 8,
        presentCount: 7,
        lateCount: 0,
        absentCount: 0,
        leaveCount: 1,
        memberRecords: [
          MemberDailyAttendance(member: members[0], status: AttendanceStatus.present, checkInTime: '09:00 AM'),
          MemberDailyAttendance(member: members[1], status: AttendanceStatus.present, checkInTime: '09:05 AM'),
          MemberDailyAttendance(member: members[2], status: AttendanceStatus.onLeave),
          MemberDailyAttendance(member: members[3], status: AttendanceStatus.present, checkInTime: '09:02 AM'),
          MemberDailyAttendance(member: members[4], status: AttendanceStatus.present, checkInTime: '08:45 AM'),
          MemberDailyAttendance(member: members[5], status: AttendanceStatus.present, checkInTime: '09:10 AM'),
          MemberDailyAttendance(member: members[6], status: AttendanceStatus.present, checkInTime: '08:58 AM'),
          MemberDailyAttendance(member: members[7], status: AttendanceStatus.present, checkInTime: '08:52 AM'),
        ],
      ),
      TeamDailyHistoryRecord(
        date: DateTime(2026, 2, 12),
        totalMembers: 8,
        presentCount: 8,
        lateCount: 0,
        absentCount: 0,
        leaveCount: 0,
        memberRecords: members.map((m) => MemberDailyAttendance(member: m, status: AttendanceStatus.present, checkInTime: '09:00 AM')).toList(),
      ),
      TeamDailyHistoryRecord(
        date: DateTime(2026, 2, 11),
        totalMembers: 8,
        presentCount: 6,
        lateCount: 1,
        absentCount: 1,
        leaveCount: 0,
        memberRecords: [
          MemberDailyAttendance(member: members[0], status: AttendanceStatus.present, checkInTime: '09:00 AM'),
          MemberDailyAttendance(member: members[1], status: AttendanceStatus.present, checkInTime: '09:12 AM'),
          MemberDailyAttendance(member: members[2], status: AttendanceStatus.present, checkInTime: '09:00 AM'),
          MemberDailyAttendance(member: members[3], status: AttendanceStatus.late, checkInTime: '09:50 AM'),
          MemberDailyAttendance(member: members[4], status: AttendanceStatus.present, checkInTime: '08:50 AM'),
          MemberDailyAttendance(member: members[5], status: AttendanceStatus.present, checkInTime: '09:05 AM'),
          MemberDailyAttendance(member: members[6], status: AttendanceStatus.absent),
          MemberDailyAttendance(member: members[7], status: AttendanceStatus.present, checkInTime: '08:55 AM'),
        ],
      ),
      TeamDailyHistoryRecord(
        date: DateTime(2026, 2, 10),
        totalMembers: 8,
        presentCount: 5,
        lateCount: 1,
        absentCount: 2,
        leaveCount: 0,
        memberRecords: [
          MemberDailyAttendance(member: members[0], status: AttendanceStatus.present, checkInTime: '09:00 AM'),
          MemberDailyAttendance(member: members[1], status: AttendanceStatus.present, checkInTime: '09:15 AM'),
          MemberDailyAttendance(member: members[2], status: AttendanceStatus.absent),
          MemberDailyAttendance(member: members[3], status: AttendanceStatus.late, checkInTime: '10:00 AM'),
          MemberDailyAttendance(member: members[4], status: AttendanceStatus.present, checkInTime: '08:50 AM'),
          MemberDailyAttendance(member: members[5], status: AttendanceStatus.present, checkInTime: '09:08 AM'),
          MemberDailyAttendance(member: members[6], status: AttendanceStatus.absent),
          MemberDailyAttendance(member: members[7], status: AttendanceStatus.present, checkInTime: '08:55 AM'),
        ],
      ),
      TeamDailyHistoryRecord(
        date: DateTime(2026, 2, 9),
        totalMembers: 8,
        presentCount: 8,
        lateCount: 0,
        absentCount: 0,
        leaveCount: 0,
        memberRecords: members.map((m) => MemberDailyAttendance(member: m, status: AttendanceStatus.present, checkInTime: '08:55 AM')).toList(),
      ),
      TeamDailyHistoryRecord(
        date: DateTime(2026, 2, 6),
        totalMembers: 8,
        presentCount: 7,
        lateCount: 1,
        absentCount: 0,
        leaveCount: 0,
        memberRecords: [
          MemberDailyAttendance(member: members[0], status: AttendanceStatus.present, checkInTime: '09:00 AM'),
          MemberDailyAttendance(member: members[1], status: AttendanceStatus.present, checkInTime: '09:05 AM'),
          MemberDailyAttendance(member: members[2], status: AttendanceStatus.present, checkInTime: '09:10 AM'),
          MemberDailyAttendance(member: members[3], status: AttendanceStatus.late, checkInTime: '09:40 AM'),
          MemberDailyAttendance(member: members[4], status: AttendanceStatus.present, checkInTime: '08:45 AM'),
          MemberDailyAttendance(member: members[5], status: AttendanceStatus.present, checkInTime: '09:00 AM'),
          MemberDailyAttendance(member: members[6], status: AttendanceStatus.present, checkInTime: '09:02 AM'),
          MemberDailyAttendance(member: members[7], status: AttendanceStatus.present, checkInTime: '08:50 AM'),
        ],
      ),
      TeamDailyHistoryRecord(
        date: DateTime(2026, 2, 5),
        totalMembers: 8,
        presentCount: 4,
        lateCount: 1,
        absentCount: 3,
        leaveCount: 0,
        memberRecords: [
          MemberDailyAttendance(member: members[0], status: AttendanceStatus.present, checkInTime: '09:00 AM'),
          MemberDailyAttendance(member: members[1], status: AttendanceStatus.absent),
          MemberDailyAttendance(member: members[2], status: AttendanceStatus.absent),
          MemberDailyAttendance(member: members[3], status: AttendanceStatus.late, checkInTime: '09:55 AM'),
          MemberDailyAttendance(member: members[4], status: AttendanceStatus.present, checkInTime: '08:40 AM'),
          MemberDailyAttendance(member: members[5], status: AttendanceStatus.present, checkInTime: '09:05 AM'),
          MemberDailyAttendance(member: members[6], status: AttendanceStatus.absent),
          MemberDailyAttendance(member: members[7], status: AttendanceStatus.present, checkInTime: '08:50 AM'),
        ],
      ),

      // January 2026
      TeamDailyHistoryRecord(
        date: DateTime(2026, 1, 30),
        totalMembers: 8,
        presentCount: 8,
        lateCount: 0,
        absentCount: 0,
        leaveCount: 0,
        memberRecords: members.map((m) => MemberDailyAttendance(member: m, status: AttendanceStatus.present, checkInTime: '09:00 AM')).toList(),
      ),
      TeamDailyHistoryRecord(
        date: DateTime(2026, 1, 29),
        totalMembers: 8,
        presentCount: 7,
        lateCount: 1,
        absentCount: 0,
        leaveCount: 0,
        memberRecords: [
          MemberDailyAttendance(member: members[0], status: AttendanceStatus.present, checkInTime: '09:00 AM'),
          MemberDailyAttendance(member: members[1], status: AttendanceStatus.present, checkInTime: '09:05 AM'),
          MemberDailyAttendance(member: members[2], status: AttendanceStatus.present, checkInTime: '09:00 AM'),
          MemberDailyAttendance(member: members[3], status: AttendanceStatus.late, checkInTime: '09:35 AM'),
          MemberDailyAttendance(member: members[4], status: AttendanceStatus.present, checkInTime: '08:45 AM'),
          MemberDailyAttendance(member: members[5], status: AttendanceStatus.present, checkInTime: '09:10 AM'),
          MemberDailyAttendance(member: members[6], status: AttendanceStatus.present, checkInTime: '09:00 AM'),
          MemberDailyAttendance(member: members[7], status: AttendanceStatus.present, checkInTime: '08:52 AM'),
        ],
      ),
      TeamDailyHistoryRecord(
        date: DateTime(2026, 1, 28),
        totalMembers: 8,
        presentCount: 6,
        lateCount: 0,
        absentCount: 1,
        leaveCount: 1,
        memberRecords: [
          MemberDailyAttendance(member: members[0], status: AttendanceStatus.present, checkInTime: '09:00 AM'),
          MemberDailyAttendance(member: members[1], status: AttendanceStatus.present, checkInTime: '09:10 AM'),
          MemberDailyAttendance(member: members[2], status: AttendanceStatus.onLeave),
          MemberDailyAttendance(member: members[3], status: AttendanceStatus.present, checkInTime: '09:00 AM'),
          MemberDailyAttendance(member: members[4], status: AttendanceStatus.present, checkInTime: '08:50 AM'),
          MemberDailyAttendance(member: members[5], status: AttendanceStatus.present, checkInTime: '09:00 AM'),
          MemberDailyAttendance(member: members[6], status: AttendanceStatus.absent),
          MemberDailyAttendance(member: members[7], status: AttendanceStatus.present, checkInTime: '08:55 AM'),
        ],
      ),
    ];
  }

  String _getMonthName(int month) {
    const months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    return months[month - 1];
  }

  void _triggerTabSwitch(int index) {
    if (_selectedTabIndex == index) return;
    setState(() {
      _isLoading = true;
      _selectedTabIndex = index;
    });
    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted) setState(() => _isLoading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeScope = ref.watch(activeTeamScopeProvider);
    final teamName = activeScope?.name ?? 'Engineering Core Team';

    // Compute Today's Roster Stat Strip Counts
    final todayPresent = _todayRoster.where((r) => r.status == AttendanceStatus.present).length;
    final todayLate = _todayRoster.where((r) => r.status == AttendanceStatus.late).length;
    final todayAbsent = _todayRoster.where((r) => r.status == AttendanceStatus.absent).length;
    final todayLeave = _todayRoster.where((r) => r.status == AttendanceStatus.onLeave).length;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: Text('Team Attendance Roster', style: AppTextStyles.pageTitle.copyWith(fontSize: 18)),
        backgroundColor: AppColors.surfaceWhite,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_outlined, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Segmented View Switcher Tab Bar
                Container(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWhite,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _triggerTabSwitch(0),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                            decoration: BoxDecoration(
                              color: _selectedTabIndex == 0 ? AppColors.primary : Colors.transparent,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Today Roster',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: _selectedTabIndex == 0 ? FontWeight.w600 : FontWeight.normal,
                                color: _selectedTabIndex == 0 ? Colors.white : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _triggerTabSwitch(1),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                            decoration: BoxDecoration(
                              color: _selectedTabIndex == 1 ? AppColors.primary : Colors.transparent,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Team History',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: _selectedTabIndex == 1 ? FontWeight.w600 : FontWeight.normal,
                                color: _selectedTabIndex == 1 ? Colors.white : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // 2. Team Scope Selector Row (Positioned inline in body, preventing AppBar title overflow)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.people_alt_outlined, size: 14, color: AppColors.textSecondary),
                        const SizedBox(width: AppSpacing.sm),
                        Text('Scope: $teamName', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      ],
                    ),
                    const TeamScopeSelector(),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // 3. Tab Content with Animated Fade Switcher
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: _isLoading
                      ? (_selectedTabIndex == 0 ? const _AttendanceRosterSkeleton() : const _TeamHistorySkeleton())
                      : (_selectedTabIndex == 0
                          ? _buildTodayRosterTab(context, todayPresent, todayLate, todayAbsent, todayLeave)
                          : _buildTeamHistoryTabContent(context)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- PART A: TODAY ROSTER TAB CONTENT ---

  Widget _buildTodayRosterTab(BuildContext context, int todayPresent, int todayLate, int todayAbsent, int todayLeave) {
    return Column(
      key: const ValueKey('today_roster_tab'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Summary KPI Stat Strip (Tabular numbers)
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md, horizontal: AppSpacing.sm),
          child: IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: _StatColumn(
                    title: 'Present',
                    value: '$todayPresent',
                    color: colorForAttendanceStatus(AttendanceStatus.present),
                  ),
                ),
                const VerticalDivider(width: 1, thickness: 0.5, color: AppColors.borderLight),
                Expanded(
                  child: _StatColumn(
                    title: 'Late',
                    value: '$todayLate',
                    color: colorForAttendanceStatus(AttendanceStatus.late),
                  ),
                ),
                const VerticalDivider(width: 1, thickness: 0.5, color: AppColors.borderLight),
                Expanded(
                  child: _StatColumn(
                    title: 'Absent',
                    value: '$todayAbsent',
                    color: colorForAttendanceStatus(AttendanceStatus.absent),
                  ),
                ),
                const VerticalDivider(width: 1, thickness: 0.5, color: AppColors.borderLight),
                Expanded(
                  child: _StatColumn(
                    title: 'On Leave',
                    value: '$todayLeave',
                    color: colorForAttendanceStatus(AttendanceStatus.onLeave),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Status Filter Chips Row
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _StatusFilterChip(
                label: 'All (${_todayRoster.length})',
                isSelected: _selectedStatusFilter == null,
                onTap: () => setState(() => _selectedStatusFilter = null),
              ),
              const SizedBox(width: AppSpacing.sm),
              _StatusFilterChip(
                label: 'Absent ($todayAbsent)',
                statusColor: colorForAttendanceStatus(AttendanceStatus.absent),
                isSelected: _selectedStatusFilter == AttendanceStatus.absent,
                onTap: () => setState(() => _selectedStatusFilter = AttendanceStatus.absent),
              ),
              const SizedBox(width: AppSpacing.sm),
              _StatusFilterChip(
                label: 'Late ($todayLate)',
                statusColor: colorForAttendanceStatus(AttendanceStatus.late),
                isSelected: _selectedStatusFilter == AttendanceStatus.late,
                onTap: () => setState(() => _selectedStatusFilter = AttendanceStatus.late),
              ),
              const SizedBox(width: AppSpacing.sm),
              _StatusFilterChip(
                label: 'On Leave ($todayLeave)',
                statusColor: colorForAttendanceStatus(AttendanceStatus.onLeave),
                isSelected: _selectedStatusFilter == AttendanceStatus.onLeave,
                onTap: () => setState(() => _selectedStatusFilter = AttendanceStatus.onLeave),
              ),
              const SizedBox(width: AppSpacing.sm),
              _StatusFilterChip(
                label: 'Present ($todayPresent)',
                statusColor: colorForAttendanceStatus(AttendanceStatus.present),
                isSelected: _selectedStatusFilter == AttendanceStatus.present,
                onTap: () => setState(() => _selectedStatusFilter = AttendanceStatus.present),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // Grouped Roster List (Order: Absent -> Late -> On Leave -> Present)
        ..._buildGroupedTodayRoster(context),
      ],
    );
  }

  // --- PART A HELPERS: GROUPED TODAY ROSTER ---

  List<Widget> _buildGroupedTodayRoster(BuildContext context) {
    final rosterToDisplay = _selectedStatusFilter == null
        ? _todayRoster
        : _todayRoster.where((r) => r.status == _selectedStatusFilter).toList();

    // Designed Empty State for zero results
    if (rosterToDisplay.isEmpty) {
      return [
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.filter_list_off_outlined, size: 28, color: AppColors.textSecondary),
                const SizedBox(height: AppSpacing.sm),
                Text('No Team Members Match Filter', style: AppTextStyles.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'No team members match the selected attendance status criteria.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ];
    }

    // Priority Grouping Order: Absent -> Late -> On Leave -> Present
    final priorityOrder = [
      AttendanceStatus.absent,
      AttendanceStatus.late,
      AttendanceStatus.onLeave,
      AttendanceStatus.present,
    ];

    final widgets = <Widget>[];

    for (final status in priorityOrder) {
      final groupMembers = rosterToDisplay.where((r) => r.status == status).toList();
      if (groupMembers.isEmpty) continue; // Omit empty status groups

      String statusTitle;
      switch (status) {
        case AttendanceStatus.absent:
          statusTitle = 'ABSENT (${groupMembers.length})';
          break;
        case AttendanceStatus.late:
          statusTitle = 'LATE ARRIVALS (${groupMembers.length})';
          break;
        case AttendanceStatus.onLeave:
          statusTitle = 'ON LEAVE (${groupMembers.length})';
          break;
        case AttendanceStatus.present:
          statusTitle = 'PRESENT TODAY (${groupMembers.length})';
          break;
        default:
          statusTitle = '${status.name.toUpperCase()} (${groupMembers.length})';
      }

      widgets.add(AppSectionHeader(title: statusTitle, isEyebrow: true));
      widgets.add(const SizedBox(height: AppSpacing.sm));

      // Build rows inside ONE grouped AppCard per status group
      final List<Widget> groupRows = [];
      for (int i = 0; i < groupMembers.length; i++) {
        final record = groupMembers[i];
        final member = record.member;
        groupRows.add(
          InkWell(
            onTap: () => context.push(RouteNames.teamMemberDetail, extra: member),
            splashColor: AppColors.textPrimary.withValues(alpha: 0.05),
            highlightColor: AppColors.textPrimary.withValues(alpha: 0.06),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
              child: Row(
                children: [
                  AppAvatar(
                    imageUrl: member.profileImageUrl ?? member.avatarUrl,
                    initials: member.name[0],
                    radius: 18,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(member.name, style: AppTextStyles.titleMedium),
                        const SizedBox(height: 2),
                        Text(
                          record.checkInTime != null
                              ? 'Punched in at ${record.checkInTime} • ${member.department}'
                              : 'No punch recorded • ${member.department}',
                          style: AppTextStyles.bodySmall.copyWith(
                            fontFeatures: AppTextStyles.tabularFontFeatures,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppStatusBadge.attendance(record.status),
                ],
              ),
            ),
          ),
        );

        // Thin 0.5px divider between member rows inside container (omitted after last row)
        if (i < groupMembers.length - 1) {
          groupRows.add(
            const Divider(
              height: 1,
              thickness: 0.5,
              color: AppColors.borderLight,
              indent: AppSpacing.lg,
              endIndent: AppSpacing.lg,
            ),
          );
        }
      }

      widgets.add(
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: groupRows,
          ),
        ),
      );
      widgets.add(const SizedBox(height: AppSpacing.md));
    }

    return widgets;
  }

  // --- PART B: TEAM HISTORY TAB CONTENT ---

  Widget _buildTeamHistoryTabContent(BuildContext context) {
    final allHistoryRecords = _generateMockHistoryData();

    // Filter history by selected month & year
    final visibleRecords = allHistoryRecords.where((r) =>
      r.date.year == _selectedHistoryMonth.year && r.date.month == _selectedHistoryMonth.month
    ).toList();

    // Compute Monthly Summary metrics with Tabular Figures
    double avgPercentage = 0.0;
    TeamDailyHistoryRecord? bestDay;
    TeamDailyHistoryRecord? lowestDay;

    if (visibleRecords.isNotEmpty) {
      final totalPct = visibleRecords.fold<double>(0.0, (sum, r) => sum + r.attendancePercentage);
      avgPercentage = totalPct / visibleRecords.length;

      final sortedForStats = List<TeamDailyHistoryRecord>.from(visibleRecords)
        ..sort((a, b) => b.attendancePercentage.compareTo(a.attendancePercentage));
      bestDay = sortedForStats.first;
      lowestDay = sortedForStats.last;
    }

    return Column(
      key: const ValueKey('team_history_tab'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Month Navigation Header (< Month YYYY >)
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left_outlined, size: 22, color: AppColors.textPrimary),
                onPressed: () {
                  setState(() {
                    _selectedHistoryMonth = DateTime(_selectedHistoryMonth.year, _selectedHistoryMonth.month - 1);
                  });
                },
              ),
              Text(
                '${_getMonthName(_selectedHistoryMonth.month)} ${_selectedHistoryMonth.year}',
                style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w600),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right_outlined, size: 22, color: AppColors.textPrimary),
                onPressed: () {
                  setState(() {
                    _selectedHistoryMonth = DateTime(_selectedHistoryMonth.year, _selectedHistoryMonth.month + 1);
                  });
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // 2. Monthly Summary Card (Average %, Best Day, Lowest Day)
        if (visibleRecords.isNotEmpty) ...[
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'MONTHLY ATTENDANCE SUMMARY',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 0.8, color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${avgPercentage.toStringAsFixed(1)}%',
                            style: AppTextStyles.kpiNumber.copyWith(color: AppColors.primary),
                          ),
                          const Text('Monthly Average', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    Container(width: 1, height: 32, color: AppColors.borderLight),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.arrow_upward_outlined, size: 12, color: AppColors.statusGreen),
                                const SizedBox(width: AppSpacing.xs),
                                Text(
                                  '${bestDay!.date.day} ${_getMonthName(bestDay.date.month).substring(0, 3)} (${bestDay.attendancePercentage.toInt()}%)',
                                  style: AppTextStyles.tabularNumber.copyWith(fontSize: 12, color: AppColors.statusGreen),
                                ),
                              ],
                            ),
                            const Text('Best Attendance', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                            const SizedBox(height: AppSpacing.xs),
                            Row(
                              children: [
                                const Icon(Icons.arrow_downward_outlined, size: 12, color: AppColors.statusRed),
                                const SizedBox(width: AppSpacing.xs),
                                Text(
                                  '${lowestDay!.date.day} ${_getMonthName(lowestDay.date.month).substring(0, 3)} (${lowestDay.attendancePercentage.toInt()}%)',
                                  style: AppTextStyles.tabularNumber.copyWith(fontSize: 12, color: AppColors.statusRed),
                                ),
                              ],
                            ),
                            const Text('Lowest Attendance', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],

        // 3. Per-Date History List Header
        const AppSectionHeader(title: 'DAILY HISTORY BREAKDOWN', isEyebrow: true),
        const SizedBox(height: AppSpacing.sm),

        // 4. Per-Date History Rows — ONE grouped AppCard container
        if (visibleRecords.isEmpty)
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.event_busy_outlined, size: 28, color: AppColors.textSecondary),
                  const SizedBox(height: AppSpacing.sm),
                  Text('No History Logged', style: AppTextStyles.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text('No attendance records found for this month.', style: AppTextStyles.bodySmall),
                ],
              ),
            ),
          )
        else
          Builder(
            builder: (context) {
              final List<Widget> dateRows = [];
              for (int i = 0; i < visibleRecords.length; i++) {
                final record = visibleRecords[i];
                final pct = record.attendancePercentage;
                Color pctColor;
                Color pctBg;

                if (pct >= 90.0) {
                  pctColor = AppColors.statusGreen;
                  pctBg = AppColors.successBg;
                } else if (pct >= 70.0) {
                  pctColor = AppColors.statusOrange;
                  pctBg = AppColors.warningBg;
                } else {
                  pctColor = AppColors.statusRed;
                  pctBg = AppColors.errorBg;
                }

                final dateStr = '${record.date.day} ${_getMonthName(record.date.month)} ${record.date.year}';
                final breakdownStr = '${record.presentCount} Present • ${record.lateCount} Late • ${record.leaveCount} On Leave • ${record.absentCount} Absent';

                dateRows.add(
                  InkWell(
                    onTap: () => _showDateDrillDownBottomSheet(context, record),
                    splashColor: AppColors.textPrimary.withValues(alpha: 0.05),
                    highlightColor: AppColors.textPrimary.withValues(alpha: 0.06),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                      child: Row(
                        children: [
                          // Normalized Outline Icon (No tinted circle background fill)
                          const Icon(Icons.event_note_outlined, size: 18, color: AppColors.textSecondary),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(dateStr, style: AppTextStyles.titleMedium),
                                const SizedBox(height: 2),
                                Text(
                                  breakdownStr,
                                  style: AppTextStyles.bodySmall.copyWith(
                                    fontFeatures: AppTextStyles.tabularFontFeatures,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),

                          // Right-aligned percentage badge with tabular figures
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 4),
                            decoration: BoxDecoration(
                              color: pctBg.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: pctColor.withValues(alpha: 0.2), width: 0.5),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(color: pctColor, shape: BoxShape.circle),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  '${pct.toInt()}%',
                                  style: AppTextStyles.tabularNumber.copyWith(
                                    fontSize: 12,
                                    color: pctColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );

                // Thin 0.5px divider between date rows inside container (omitted after last row)
                if (i < visibleRecords.length - 1) {
                  dateRows.add(
                    const Divider(
                      height: 1,
                      thickness: 0.5,
                      color: AppColors.borderLight,
                      indent: AppSpacing.lg,
                      endIndent: AppSpacing.lg,
                    ),
                  );
                }
              }

              return AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: dateRows,
                ),
              );
            },
          ),
      ],
    );
  }

  // --- PART B HELPERS: DATE DRILL-DOWN BOTTOM SHEET ---

  void _showDateDrillDownBottomSheet(BuildContext context, TeamDailyHistoryRecord record) {
    final dateStr = '${record.date.day} ${_getMonthName(record.date.month)} ${record.date.year}';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceWhite,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Attendance Breakdown', style: AppTextStyles.titleLarge),
                        Text(dateStr, style: AppTextStyles.bodySmall),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_outlined, size: 20, color: AppColors.textSecondary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const Divider(height: 16),

                // Stat Summary Row for this date with Tabular Figures
                Row(
                  children: [
                    Text('Present: ${record.presentCount}', style: AppTextStyles.tabularNumber.copyWith(fontSize: 11, color: AppColors.statusGreen)),
                    const SizedBox(width: AppSpacing.md),
                    Text('Late: ${record.lateCount}', style: AppTextStyles.tabularNumber.copyWith(fontSize: 11, color: AppColors.statusOrange)),
                    const SizedBox(width: AppSpacing.md),
                    Text('On Leave: ${record.leaveCount}', style: AppTextStyles.tabularNumber.copyWith(fontSize: 11, color: AppColors.statusBlue)),
                    const SizedBox(width: AppSpacing.md),
                    Text('Absent: ${record.absentCount}', style: AppTextStyles.tabularNumber.copyWith(fontSize: 11, color: AppColors.statusRed)),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // Member Roster Breakdown List
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: record.memberRecords.length,
                    itemBuilder: (context, index) {
                      final item = record.memberRecords[index];
                      final member = item.member;

                      return Container(
                        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: AppCard(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                          onTap: () {
                            Navigator.pop(context);
                            context.push(RouteNames.teamMemberDetail, extra: member);
                          },
                          child: Row(
                            children: [
                              AppAvatar(
                                imageUrl: member.profileImageUrl ?? member.avatarUrl,
                                initials: member.name[0],
                                radius: 16,
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(member.name, style: AppTextStyles.titleMedium.copyWith(fontSize: 13)),
                                    Text(
                                      item.checkInTime != null ? 'Punch: ${item.checkInTime}' : 'No punch recorded',
                                      style: AppTextStyles.bodySmall.copyWith(fontFeatures: AppTextStyles.tabularFontFeatures),
                                    ),
                                  ],
                                ),
                              ),
                              AppStatusBadge.attendance(item.status),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// --- STAT COLUMN COMPONENT ---

class _StatColumn extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _StatColumn({
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          value,
          style: AppTextStyles.statNumber.copyWith(color: color),
        ),
        const SizedBox(height: 2),
        Text(title, style: AppTextStyles.bodySmall),
      ],
    );
  }
}

// --- STATUS FILTER CHIP COMPONENT ---

class _StatusFilterChip extends StatelessWidget {
  final String label;
  final Color? statusColor;
  final bool isSelected;
  final VoidCallback onTap;

  const _StatusFilterChip({
    required this.label,
    this.statusColor,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = statusColor ?? AppColors.primary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? activeColor.withValues(alpha: 0.12) : AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected ? activeColor : AppColors.borderLight,
            width: isSelected ? 1.0 : 0.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (statusColor != null) ...[
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
            Text(
              label,
              style: AppTextStyles.bodySmall.copyWith(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? activeColor : AppColors.textPrimary,
                fontFeatures: AppTextStyles.tabularFontFeatures,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- SKELETON PLACEHOLDERS FOR TEAM ATTENDANCE ---

class _AttendanceRosterSkeleton extends StatelessWidget {
  const _AttendanceRosterSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('roster_skeleton'),
      children: [
        Container(
          height: 60,
          decoration: BoxDecoration(
            color: AppColors.borderLight.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ...List.generate(
          2,
          (index) => Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.md),
            height: 120,
            decoration: BoxDecoration(
              color: AppColors.borderLight.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );
  }
}

class _TeamHistorySkeleton extends StatelessWidget {
  const _TeamHistorySkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('history_skeleton'),
      children: [
        Container(
          height: 70,
          decoration: BoxDecoration(
            color: AppColors.borderLight.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Container(
          height: 200,
          decoration: BoxDecoration(
            color: AppColors.borderLight.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ],
    );
  }
}
