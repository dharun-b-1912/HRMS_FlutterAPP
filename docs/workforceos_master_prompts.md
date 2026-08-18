# WorkforceOS Color System → HRMS Flutter App — Master Prompts

Extracted 1:1 from the reference sheet ("Deep Forest + Soft Gray"). Section 0 is the shared design-system contract every screen prompt inherits — paste it once into your Flutter theme (`lib/app/theme/`), then use each numbered screen prompt as-is with a code-gen agent (or build manually) against your existing feature-first + Riverpod + go_router architecture.

---

## 0. GLOBAL DESIGN SYSTEM (paste into every screen prompt)

```
You are building a screen for "WorkforceOS", a Flutter HRMS app. Follow this design
system EXACTLY — no substituted colors, sizes, or radii.

COLOR PALETTE
Primary / Forest
  primary900   #14532D   (headers, primary buttons, nav active state, hero cards)
  primary800   #0B3D23   (deep gradient end, pressed states)
  primary600   #1E6B45   (secondary accents, icons on light bg)
  primary100   #DCFCE7   (selected chip bg, subtle highlight bg)
  primary50    #ECFCF0   (screen background tint, card bg on hero sections)

Neutral
  gray50   #F6F7F9  (app scaffold background)
  gray100  #F1F3F2  (card/section background)
  gray200  #E6E9E7  (dividers, borders, unselected chip bg)
  gray400  #A8B2AD  (disabled text, placeholder icons)
  gray600  #47524D  (secondary/body text)
  gray900  #1C2822  (primary text, headings)

Semantic
  success #16A34A   (Approved, Present, positive deltas)
  warning #D97706   (Pending, attention badges)
  error   #DC2626   (Rejected, overdue, destructive)
  info    #2563EB   (informational badges/links)

TYPOGRAPHY (font weight names map to Flutter FontWeight)
  display1   32px  Bold      → page hero numbers (e.g. Net Pay figure)
  display2   24px  Bold      → screen greeting / large stat
  heading1   20px  SemiBold  → section titles, app bar titles
  heading2   16px  SemiBold  → card titles, list item titles
  body1      14px  Regular   → primary body/list text
  body2      12px  Regular   → secondary/meta text
  caption    11px  Regular   → timestamps, tiny labels

UI COMPONENTS
  Primary Button   → filled primary900, white text, radius 12px, height 48-52px
  Outline Button    → transparent fill, 1px primary900 border, primary900 text, radius 12px
  Chip (selected)   → primary900 bg, white text, radius 20px (pill)
  Chip (unselected) → gray100 bg, gray600 text, radius 20px (pill)
  Status badge      → pill radius 20px, 12px semibold text, soft-tint bg + solid text color:
                       Approved: bg success@10% / text success
                       Pending:  bg warning@10% / text warning
                       Rejected: bg error@10%   / text error
                       Info:     bg info@10%    / text info

ICON STYLE
  Linear (outline, not filled) icons, 2px stroke weight, rounded line caps/joins.
  Use an icon set that supports this (e.g. Phosphor/Lucide "regular" or Material Symbols
  outlined at weight 400 — never filled/solid icons).

RADIUS SCALE
  r4, r8, r12, r16, r24 — cards use r16, buttons/chips use r12/r20(pill), small
  elements (tags, icon chips) use r8, avatars/large hero cards use r24.

ELEVATION / SHADOW SCALE
  level0: none
  level1: y=1, blur=3, color=#1C2822 @ 6% opacity   (list rows, flat cards)
  level2: y=2, blur=8, color=#1C2822 @ 8% opacity   (floating cards, bottom nav)
  level3: y=4, blur=16, color=#1C2822 @ 10% opacity (hero cards, modals, sheets)

GLOBAL LAYOUT RULES
  - Scaffold background: gray50.
  - App bar: transparent/gray50, gray900 title text (heading1), no elevation unless scrolled.
  - Standard screen padding: 16px horizontal.
  - Card spacing: 12px vertical gap between stacked cards, 16px internal card padding.
  - Bottom nav: 5 items — Home, Work, Menu (wide layout) OR the app's existing 5-tab
    set (Home, Attendance, Leave, Menu, Profile per our current IA) — active icon+label
    in primary900, inactive in gray400, bar bg white with level2 shadow, radius top r16.
  - Avatars: circle, r24/full, thin 1px gray200 border when on light bg.
  - Hero/summary cards (top of a screen) get a soft gradient primary900→primary800 OR
    solid primary900 with white text, radius r16-r24, shadow level3.
  - Secondary content cards: white or gray100 bg, radius r16, shadow level1, no gradient.
  - Consistent status-color mapping is reused everywhere: Approved/Present=success,
    Pending=warning, Rejected/Absent=error, Info/neutral=info. Never remix these per screen.

Build using our existing Flutter architecture: feature-first folder under
lib/features/<feature>/presentation, Riverpod for state, go_router for nav, and pull
every color/text style/radius/shadow from centralized tokens in lib/app/theme/
(AppColors, AppTextStyles, AppRadius, AppSpacing) rather than hardcoding hex/px values
in the widget tree.
```

---

## 1. Dashboard (Home)

```
[Insert Section 0 design system]

Build the Home/Dashboard screen.

Header: "Good morning, {firstName}" in display2 gray900, date below in body2 gray600,
notification bell icon (linear, gray900, small unread dot in error) + circular avatar
(r24, 40px) top-right.

Hero card "Today's Attendance": gradient primary900→primary800, radius r24, shadow
level3, white text. Top row: label "Today's Attendance" (body2, white@80%) + status
pill "Present" (white bg, primary900 text, pill). Center: check-in time in display1
white ("08:56 AM"), caption below "Checked in" (white@70%). Bottom: full-width white
Primary-style button but inverted (white bg, primary900 text) labeled "Check Out",
radius r12.

Quick Actions: 2x2 grid of gray100 cards (r16, level1 shadow), each with a linear icon
in a small primary100-bg icon chip (r8) top-left, label below in heading2 gray900:
Attendance, Leave, Requests, Payslip.

"Needs Your Attention" section: heading2 title + "View all" link (body2 primary900,
right-aligned same row). Below: stacked gray100 list cards (r16, level1), each row =
colored dot/icon (warning or info tint) + title (body1 gray900) + meta line (caption
gray600) + trailing chevron.

Bottom row: two side-by-side stat cards (r16, level1, white bg): "Net Pay" with amount
in heading1 gray900 + caption "Paid - {date}"; "Goal Progress" with percentage in
heading1 + a thin primary600 progress bar + caption "{x} of {y} goals completed".

Bottom nav: 5 tabs per Section 0, Home active.
```

---

## 2. Attendance

```
[Insert Section 0 design system]

App bar: back-less title "Attendance" heading1, filter/calendar icon top-right.

View switcher: 3-segment pill toggle "Day | Week | Month" — active segment primary900
bg white text, inactive transparent gray600 text, whole control gray100 bg pill r20.

Date nav row: "< Monday, 17 August 2026 >" body1 gray900 centered, chevrons gray600.

Status card: white bg, r16, level1 shadow. Row 1: success-colored circular check icon
+ time in heading1 gray900 ("08:56 AM") + caption "Checked In" gray600. Row 2 (below,
separated by divider gray200): pulsing/dot icon in primary600 + "Working" heading2 +
caption "Since 08:56 AM". Full-width Primary Button "Check Out" at bottom of card.

"Today's Timeline": heading2 title. Vertical timeline list: each row = small colored
dot (primary900 for completed events) connected by a thin gray200 vertical line, label
(body1 gray900) left, time (body2 gray600) right-aligned. Entries: Checked In, Break
Start, Break End, Check Out (show "--:--" in gray400 if not yet occurred).

Bottom nav per Section 0, Attendance/Work tab active.
```

---

## 3. Leave Requests

```
[Insert Section 0 design system]

App bar: back arrow + "Leave Requests" heading1 + filter icon right.

Filter tabs: horizontal pill row "All | Pending | Approved | Rejected" — same
selected/unselected chip styling as Section 0, active count optional as small badge.

List: vertical stack of leave cards, white bg, r16, level1 shadow, 12px gap. Each card
layout: left column = date block (gray100 r8 chip, month abbreviation caption gray600
on top, day number heading2 gray900 below, e.g. "AUG / 18"); center = leave type
heading2 gray900 ("Annual Leave"), reason line body2 gray600 ("Family function"),
applied-date caption gray400; right = status badge (Approved/Pending/Rejected per
Section 0 semantic mapping) top-aligned.

For multi-day leaves, date block shows a range in the day number slot (e.g. "12-14")
and card shows duration in the reason line (e.g. "3 days").

Sticky bottom: full-width Primary Button "+ Apply for Leave", r12, fixed above bottom
nav with white/gray50 backdrop and level2 shadow separating it from the list.

Bottom nav per Section 0.
```

---

## 4. Payslip Details

```
[Insert Section 0 design system]

App bar: back arrow + "Payslip Details" heading1 + download icon right.

Hero payslip card: gradient primary900→primary800, r24, shadow level3, white text,
generous 20-24px internal padding. Top row: "AUGUST 2026" body2 white@80% left, "Paid"
status pill (white bg, success text) right. Middle: "Net Pay" caption white@70%, amount
in display1 white below, small caption "Paid on 31 Aug 2026" white@70%.

Below hero, two flat sections in a white/gray100 card (r16, level1), separated by a
gray200 divider:
  "Earnings" heading2 gray900 header row with total amount right-aligned (heading2).
  Line items (body1 label gray900 left / body1 amount gray900 right): Basic Salary,
  House Rent Allowance, Special Allowance, Other Allowance.

  "Deductions" heading2 header row with total amount right-aligned in error color.
  Line items: Provident Fund, Professional Tax, Income Tax, Other Deductions (amounts
  in gray900, not necessarily error-colored per line — only the section total may use
  error tint sparingly).

Divider, then a bold summary row: "Net Pay" heading1 gray900 left / amount heading1
primary900 right, slightly larger card padding to separate as the final total.

Sticky/bottom Outline Button "View Full Payslip (PDF)" full width, r12, trailing
chevron icon.

Bottom nav per Section 0.
```

---

## 5. Company Updates

```
[Insert Section 0 design system]

App bar: back arrow + "Company Updates" heading1 + filter icon right.

Filter tabs: pill row "All | Policy | Memo | Circular | Event" per Section 0 chip style.

Featured/important banner card (if an item is flagged important): primary900 solid bg
(not gradient), r16, level2 shadow, white text. Left: small "IMPORTANT" eyebrow label
(caption, white@70%, letterspaced). Title in heading2 white ("Updated Attendance
Policy"), description body2 white@85%, meta line caption white@60% ("{date} · {dept}"),
"Read More →" link body2 white bold. Right side: circular icon chip (white@15% bg) with
a linear check/shield icon.

Below, a plain vertical list (no card chrome, just gray200 divider between rows) of
update items: left = category icon in a small tinted circle (color per category — Policy
=info, Circular=warning, Memo=primary600, Event=success), category label caption
gray600 above title; center = title heading2 gray900 + meta caption gray400 ("{date} ·
{author}"); right = small chevron or unread dot in error.

Bottom nav per Section 0, Menu tab active (Company Updates lives under Menu > HR Tools
or My Workspace per our existing IA).
```

---

## 6. Profile Side Drawer (dark nav panel)

```
[Insert Section 0 design system]

This is the left navigation drawer, distinct from the other screens: solid primary900
background (not gradient), full height, white/light text throughout, r0 (edge-to-edge).

Top block: circular avatar (r24, 56-64px) with thin white@30% border, name heading2
white below it, role/title body2 white@70% below name ("UI/UX Designer").

Nav list: vertical items, each row = linear icon (white@80%) + label (body1 white),
16px vertical padding, no dividers needed (rely on spacing), active/current item gets
a subtle white@10% bg pill (r12) behind icon+label. Items: Profile, My Documents,
Notifications (with small unread-count badge in white/primary contrast), Performance,
Learning, Company Updates, Settings, Help & Support, then a visually separated (extra
top margin + thin white@15% divider) final row: Logout (icon + label in a slightly
muted white@70%, or error-tinted if you want logout to read as destructive).

Bottom nav per Section 0 still renders under/behind the drawer on the base screen.
```

---

## 7. Documents

```
[Insert Section 0 design system]

App bar: back arrow + "Documents" heading1.

Search bar: gray100 bg, r12, leading search icon gray400, placeholder "Search
documents" body1 gray400, full width, 44-48px height.

Filter tabs: pill row "All | Payslip | Policy | ID Cards | Other" per Section 0.

List: vertical stack of document rows, white bg, r16, level1 shadow, 12px gap. Each
row: left = file-type icon in a tinted rounded-square chip (r8) — color varies by type
(PDF=error tint, image/JPG=info tint, doc=primary tint); center = document title
heading2 gray900 ("August 2026 Payslip"), meta line body2 gray600 ("PDF · 245 KB");
right = date caption gray400 top-aligned ("31 Aug 2026") with optional download icon
below it.

Bottom nav per Section 0.
```

---

## 8. Notifications

```
[Insert Section 0 design system]

App bar: back arrow + "Notifications" heading1 + "Mark all as read" body2 primary900
link, right-aligned.

Filter tabs: pill row "All | Unread (with count badge) | Important" per Section 0.

List: grouped by recency if useful, otherwise flat vertical stack, each row = leading
icon in tinted circle matching notification category (leave=primary600, payslip=info,
performance=success, general=warning) + unread indicator (small solid error dot,
top-right of icon, only if unread — read items show no dot and slightly muted gray600
text instead of gray900); center = title body1 (gray900 if unread/bold-ish via
SemiBold, gray600 Regular if read), description body2 gray600 max 2 lines, timestamp
caption gray400 below; whole row gets a very subtle primary50 bg tint if unread, white
if read. 12px gap or thin divider between rows, r16 per row if using card style.

Bottom nav per Section 0.
```

---

## 9. Performance

```
[Insert Section 0 design system]

App bar: back arrow + "Performance" heading1 + notification bell icon right.

Sub-context label: body2 gray600 ("2026 Annual Cycle").

Hero progress card: gradient primary900→primary800, r24, shadow level3, white text.
"Overall Progress" caption white@70%, big percentage display1 white ("80%") below,
thin white@30% progress track with white fill bar, caption below bar white@70% ("{x}
of {y} goals completed").

"Goals" section: heading2 + "View all" link (body2 primary900) same row. List of goal
rows (white/gray100 card r16 level1 or plain divided list): title body1 gray900 left,
status badge right using Section 0 semantic mapping (Completed=success badge styled
"Approved" pattern, In Progress=warning/info badge, Not Started=neutral gray badge).

"Upcoming Training" section: heading2 title. List rows: title heading2 gray900, date
range caption gray600 below ("{startDate} - {endDate}"), status pill right ("Online" /
in-progress state) using info/primary tint pill.

Bottom nav per Section 0, Menu tab active.
```

---

## 10. Learning

```
[Insert Section 0 design system]

App bar: back arrow + "Learning" heading1.

Filter tabs: pill row "My Learning | Completed | Certifications" per Section 0.

"In Progress" section heading2. Card list (white bg, r16, level1): each card — course
title heading2 gray900, due-date caption gray600 ("Due {date}"), thin progress bar
(gray200 track, primary600 fill) with percentage label body2 gray900 right-aligned
above or beside the bar (e.g. "66%").

Repeat pattern for additional in-progress items with varying progress fills and
progress-bar color intensity if you want a subtle success-tinted bar once >80%.

Bottom nav per Section 0, Menu tab active.
```

---

## 11. Profile

```
[Insert Section 0 design system]

App bar: back arrow + "Profile" heading1 + edit/notification icon right.

Header card: primary900 solid bg, r16-r24, shadow level2/3, white text. Circular
avatar (r24, 64-72px, white border) left, next to name heading1 white ("Dharun"),
role body2 white@80% ("UI/UX Designer"), employee-ID caption white@60% ("EMP00123")
stacked below name.

"Personal Information" section heading2 gray900. Plain key-value rows (label caption
gray600 above value body1 gray900, OR label left/value right — match reference:
label left body2 gray600, value right body1 gray900): Email, Phone, Department, Date
of Joining. Use gray100 card r16 level1 wrapping the block, thin gray200 divider
between rows.

"Emergency Contact" section heading2 gray900, same row styling as above in its own
gray100 card.

Bottom nav per Section 0, Profile tab active.
```

---

## 12. Settings

```
[Insert Section 0 design system]

App bar: back arrow + "Settings" heading1.

Grouped sections, each with a heading2 gray600 (uppercase, letterspaced, caption-size
if you want it subtler) section label, followed by a white/gray100 card (r16, level1)
containing rows with gray200 dividers between them, no divider after the last row.

"Preferences": rows = leading linear icon (gray900) + label body1 gray900 + trailing
value/state on the right (e.g. "English" body2 gray600 + chevron for Language; "System"
body2 gray600 + chevron for Theme; a Switch/Toggle component styled primary900-on/
gray300-off track for Push Notifications and Privacy-type booleans).

"Account": same row pattern — Change Password (chevron), Biometric Login (toggle,
switched ON = primary900 track), About with trailing version caption gray400
("WorkforceOS v1.0.0").

Toggle component spec: track r-full pill, 51x31px approx, ON = primary900 fill white
thumb, OFF = gray300 fill white thumb, per Section 0 shadow level1 on thumb only.

Bottom nav per Section 0, Profile/Menu tab active.
```
