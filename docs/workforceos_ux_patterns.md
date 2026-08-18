# WorkforceOS Mobile HRMS — UX Patterns & Screen Composition System

This document establishes the UX Architecture, Composition Guidelines, and Non-Destructive Screen Audit for the WorkforceOS Mobile Application.

---

## 1. Core Product & UX Principles

### Mobile Workforce OS Mental Model
- WorkforceOS is a **mobile workforce operating system**, not a desktop HRMS squeezed into a phone.
- Prioritize: **Speed**, **Clarity**, **Action**, **Context**, **Low Cognitive Load**, **One-Handed Mobile Accessibility**.

### User-Centric Viewport Hierarchy
Every screen MUST answer 5 questions in the first viewport:
1. **Where am I?** (App bar / title context)
2. **What is important here?** (Primary status / summary)
3. **What can I do?** (One obvious primary CTA)
4. **What requires my attention?** (Pending items / alerts)
5. **What happens next?** (Clear system feedback)

---

## 2. Role-Based UX Architecture

### 1. Employee Role (`UserRole.employee`)
- **Mental Model**: *"What do I need to do right now?"*
- **Density**: Low-to-medium density.
- **Priority**: Shift Check In/Out, pending approvals, leave balances, payslips, quick requests.

### 2. Team Lead Role (`UserRole.teamLead`)
- **Mental Model**: *"What needs my attention from my team today?"*
- **Density**: Medium density.
- **Priority**: Live team roster, attendance exceptions, pending leave approvals, team task status.

### 3. Manager Role (`UserRole.manager`)
- **Mental Model**: *"What is happening across my team and operational units?"*
- **Density**: Medium-to-high density.
- **Priority**: Department availability summaries, approval center, performance metrics, team reports (`fl_chart`).

### 4. HR Role (`UserRole.hr`)
- **Mental Model**: *"What is happening across the entire organization?"*
- **Density**: High operational density (structured rows & summary metrics).
- **Priority**: Headcount stats, org directory, company announcements, policy compliance.

---

## 3. The 20 Canonical WorkforceOS UX Patterns

1. **Dashboard Pattern**: Greeting → Context/Shift State → Primary Action → Quick Actions → Needs Attention → Recent Activity.
2. **Detail Pattern**: Context Hero → Primary Information → Important Metadata (`LabelValueRow`) → Action Strip → History Log.
3. **List Pattern**: Page Title → Contextual Filter Bar → Summary Metric → `AppListTile` rows with internal dividers (avoid wrapping every item in `AppCard`).
4. **Form Pattern**: Form Header → Required Fields → Progressive Disclosure for optional inputs → Primary Action CTA (`AppPrimaryAction`).
5. **Approval Workflow Pattern**: Requester Card → Details → Evidence/Balances → Status Badge → Decision Buttons (`Approve` Teal, `Reject` Red outline).
6. **Timeline Pattern**: Chronological vertical step audit trail (Date → Event → Actor → Status).
7. **Financial Pattern**: Period Selector → Net Pay KPI → Payment Status → Itemized Breakdown (Earnings & Deductions) → Download Action. Restrained typography (`FontFeature.tabularFigures`).
8. **Profile Pattern**: Header Avatar Card → Employment Details → Personal Metadata → Statutory Identifiers (Masked) → Security/Settings.
9. **Search Pattern**: Contextual search bar (`AppTextField`) + instant filtering list.
10. **Filter Pattern**: Horizontal `AppChip` strip (`All`, `Pending`, `Approved`, `Rejected`) or modal bottom sheet.
11. **Empty State Pattern**: Icon + Clear Title + Explanation + Action CTA (`AppEmptyState`).
12. **Error State Pattern**: Error Icon + Title + Explanation + Retry CTA (`AppErrorState`).
13. **Loading State Pattern**: Inline skeleton shimmers for lists/cards, localized button loading spinners for actions.
14. **Success State Pattern**: Brief toast / sheet confirmation with clear immediate status update.
15. **Confirmation Pattern**: Clear impact framing ("Cancel Leave Request?") with explicit primary ("Keep") and secondary ("Cancel") CTAs.
16. **Bottom Sheet Pattern**: Reserved for quick selections, filters, and short forms under 3 inputs; full screens for multi-step workflows.
17. **Primary Action Rules**: Exactly ONE prominent Teal (`#0D9488`) primary action button per screen.
18. **Role-Based Composition Rules**: Adapt information density per role without breaking font sizes or layout grid.
19. **Mobile Navigation Rules**: Persistent 5-tab bottom nav shell with single-signal active tab indicator.
20. **Information Hierarchy Rules**: Position, typography (`Plus Jakarta Sans`), and spacing (`4, 8, 12, 16, 20, 24, 32, 40, 48` px) communicate importance before visual decoration.

---

## 4. Screen-by-Screen UX Audit

### 1. SCREEN: Employee Dashboard (`DashboardScreen`)
- **USER GOAL**: Track daily shift, manage clock in/out, view pending requests.
- **PRIMARY ACTION**: Shift Check In / Check Out button (`TimeTrackerWidget`).
- **PRIMARY INFORMATION**: Current time, shift duration, check-in timestamp.
- **SECONDARY INFORMATION**: Quick action modules (Attendance, Leave, Payroll, Requests).
- **CURRENT PROBLEM**: Previously had multiple competing visual cards.
- **RECOMMENDED PATTERN**: Dashboard Pattern (Shift state top, Quick Action grid middle, Needs Attention bottom).
- **IMPLEMENTATION STATUS**: Pattern ready / Refined.

### 2. SCREEN: Attendance Screen (`AttendanceScreen`)
- **USER GOAL**: Inspect weekly attendance records and monthly stats.
- **PRIMARY ACTION**: Select date pill or change month scope.
- **PRIMARY INFORMATION**: Present / Late / Absent summary stat strip.
- **SECONDARY INFORMATION**: `WeekAttendanceStrip` date pills & daily logs.
- **CURRENT PROBLEM**: Individual boxed cards created "boxes inside boxes".
- **RECOMMENDED PATTERN**: List Pattern (Grouped container with divider-separated `AppListTile` rows).
- **IMPLEMENTATION STATUS**: Pattern ready / Refined.

### 3. SCREEN: Leave Screen (`LeaveScreen`)
- **USER GOAL**: Check leave balance breakdown and apply for leave.
- **PRIMARY ACTION**: "Apply Leave" primary CTA button.
- **PRIMARY INFORMATION**: Casual, Sick, and Earned leave balances (`SegmentedProgressCard`).
- **SECONDARY INFORMATION**: Leave request log items with `AppStatusBadge`.
- **RECOMMENDED PATTERN**: Detail & Form Pattern (Balance summary top, bottom-pinned CTA, request history list below).
- **IMPLEMENTATION STATUS**: Pattern ready / Refined.

### 4. SCREEN: Requests Screen (`RequestsScreen`)
- **USER GOAL**: Submit and monitor status of employee requests.
- **PRIMARY ACTION**: "Submit Request" floating / bottom action button.
- **PRIMARY INFORMATION**: Filterable request category grid & pending items.
- **SECONDARY INFORMATION**: Request status badge logs.
- **RECOMMENDED PATTERN**: List & Filter Pattern (`AppChip` status filter strip top, `AppListTile` log items).
- **IMPLEMENTATION STATUS**: Pattern ready / Refined.

### 5. SCREEN: Payroll Screen (`PayrollScreen`)
- **USER GOAL**: Inspect monthly payslip and salary breakdown.
- **PRIMARY ACTION**: "View / Download Payslip" CTA button.
- **PRIMARY INFORMATION**: Net Pay KPI (`₹45,000`) and payment date.
- **SECONDARY INFORMATION**: Itemized earnings and deductions.
- **RECOMMENDED PATTERN**: Financial Pattern (Restrained, high-readability figures with tabular font features).
- **IMPLEMENTATION STATUS**: Pattern ready / Refined.

### 6. SCREEN: Profile Screen (`ProfileScreen`)
- **USER GOAL**: View employment records and statutory details.
- **PRIMARY ACTION**: Account / Role switcher button.
- **PRIMARY INFORMATION**: Name, designation, employee ID, avatar.
- **SECONDARY INFORMATION**: `StatStrip` headcount stats & masked statutory identifiers.
- **RECOMMENDED PATTERN**: Profile Pattern (Structured sections with `LabelValueRow` pairs).
- **IMPLEMENTATION STATUS**: Pattern ready / Refined.

### 7. SCREEN: Menu Screen (`MenuScreen`)
- **USER GOAL**: Access role-based navigation hub features.
- **PRIMARY ACTION**: Tap feature grid item.
- **PRIMARY INFORMATION**: Role-specific sections (Team Management for TL/Manager, HR Tools for HR).
- **SECONDARY INFORMATION**: ESS Workspace items & Settings shortcut.
- **RECOMMENDED PATTERN**: Navigation Hub Pattern (Icon left, title center, badge right).
- **IMPLEMENTATION STATUS**: Pattern ready / Refined.

### 8. SCREEN: Team Management (`TeamScreen` / `TeamMemberDetailScreen`)
- **USER GOAL**: Manage team roster, review member details, perform approvals.
- **PRIMARY ACTION**: Tap team member card / Call or Email member.
- **PRIMARY INFORMATION**: Full photo hero gradient, member status, contact pill buttons.
- **SECONDARY INFORMATION**: `StatStrip` team attendance & employee details.
- **RECOMMENDED PATTERN**: Approval & Detail Pattern (Option B photo hero top, overlapping action CTAs).
- **IMPLEMENTATION STATUS**: Pattern ready / Refined.
