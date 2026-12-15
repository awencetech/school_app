---
phase: "1"
slug: "complete-and-verify-the-student-menu"
status: draft
shadcn_initialized: false
preset: none
created: "2026-12-14"
---

# Phase 1 — UI Design Contract

> Visual and interaction contract for the exact authenticated Student Menu screen. Generated for gsd-planner and gsd-executor.

---

## Design System

| Property | Value |
|----------|-------|
| Tool | none |
| Preset | not applicable |
| Component library | Flutter Material 3 |
| Icon library | Material Icons |
| Font | Google Fonts Poppins |

Use `AppTheme.light`, `AppColors`, `AppTextStyles`, `AppLocalizations`, and existing Material widgets. Do not introduce shadcn, a new component library, a second theme, or a new icon package.

---

## Scope and Source

- Redesign only `lib/screens/student/student_menu_screen.dart` and its directly required state/presentation behavior.
- Preserve the existing app branding: top bar `#363B60`, primary `#333856`, background `#F4F5F8`, white cards, Poppins, and 16 px rounded cards.
- Do not redesign dashboards, footer widgets outside this screen, or any unrelated destination.
- Do not add Feedback, Pick Up, or any new menu item.
- Do not add backend endpoints, fabricated records, or invented success actions.

---

## Spacing Scale

Declared values (multiples of 4):

| Token | Value | Usage |
|-------|-------|-------|
| xs | 4px | Inline icon/detail gaps |
| sm | 8px | Compact grid gaps, icon/text gaps |
| md | 16px | Page horizontal padding, profile and card detail spacing |
| lg | 24px | Between profile identity, section heading, and major sections |
| xl | 32px | Wide-layout section gaps |
| 2xl | 48px | Major responsive sections only |
| 3xl | 64px | Desktop page-level separation only |

Exceptions:
- Footer controls are at least 48 px tall in each 1/5 footer cell.
- Cards remain at least 132 px tall and use 8 px grid gaps.
- Safe-area inset plus 16 px minimum edge padding; never reduce touch targets below 48 px.
- No other gap, padding, margin, or inset may use a value outside this token table.

---

## Typography

Use exactly these 4 Poppins roles and 2 weights:

| Role | Size | Weight | Line Height |
|------|------|--------|-------------|
| Display | 22px | 600 | 1.2 |
| Heading | 18px | 600 | 1.2 |
| Body | 14px | 400 | 1.5 |
| Label | 12px | 400 | 1.2 |

- App-bar title: Heading 18 px, weight 600, white.
- Profile name: Heading 18 px, weight 600, primaryText.
- Profile details: Label 12 px, weight 400, secondaryText; truncate with ellipsis only when the available line is too short.
- “Student Services” heading: Heading 18 px, weight 600.
- Menu-card label: Label 12 px, weight 400; center-aligned, one line when possible, maximum two lines.
- Footer label: Label 12 px, weight 400, white; maximum one line.
- State/error text: Body 14 px, weight 400.

---

## Color

| Role | Value | Usage |
|------|-------|-------|
| Dominant (60%) | `#F4F5F8` | Scaffold and page background |
| Secondary (30%) | `#FFFFFF` | Profile card, menu cards, and secondary surfaces |
| Accent (10%) | existing icon/card accents | Service icons and restrained selected state only |
| Top bar / nav | `#363B60` / `#333856` | App bar and five-item footer |
| Primary text | `#222222` | Titles and card labels |
| Secondary text | `#4A4A4A` | Profile details and supporting text |
| Destructive | `ThemeData.colorScheme.error` | Logout confirmation destructive action only |

Accent reserved for:
- The existing 48 px colored icon tile in each menu card.
- Footer selected item icon/label.
- Primary retry action if the existing theme renders it as primary.

Do not add a decorative accent gradient, new banner color, or accent to profile text. Service card icon accent colors remain the existing per-item colors and icon style.

---

## Screen Contract

### Visual Hierarchy
- The primary visual anchor is the authenticated student identity card: its real profile image or person-avatar, name, and identity details are the first content-level point of recognition after the app bar.
- Visual hierarchy, top to bottom: header (`Student Menu`) -> authenticated identity card -> `Student Services` section heading and 10-card grid -> fixed five-item footer.
- Preserve the existing top bar, white identity/card surfaces, Poppins typography, and restrained service-icon accents; do not introduce a banner, hero illustration, gradient, or competing focal area.

### Header
- Scaffold app bar: `#363B60`, no elevation.
- Leading control: back arrow, tooltip “Back”, minimum 48 x 48 px, `AppColors.white`.
- Title: exact text “Student Menu”, centered.
- Back behavior: pop the previous route when possible; when opened directly or without a prior route, replace with `AppRoutes.studentDashboard`.
- Header must remain stable when the profile or menu body is loading.

### Student Identity
- Render a single profile card from the authenticated profile API.
- Identity fields: name, `Student ID: {value}`, `Admission No.: {value}`, and `Class: {class - section}`.
- A missing field is omitted; it must not be replaced with placeholder person, ID, grade, or year data.
- Use the existing profile image when present; otherwise use a centered `person` icon on a 76 x 76 px primary-tinted avatar.
- On narrow screens, keep avatar 76 px and identity text in an expanded column. If text cannot fit, ellipsize each detail line rather than wrapping the card or increasing width.
- Loading: a 112 px white card with a circular progress placeholder and linear progress indicator.
- Error/null: white card, readable 14 px state text, and a “Retry student profile” button for an error. “Student profile unavailable.” for null data. Never show stale profile data after an error.

### Menu Card Grid
- Section heading exact text: “Student Services”.
- Exact 10 cards, in this order:
  1. Student Info
  2. Attendance / Apply Leave
  3. Exam Score
  4. Student Diary
  5. Achievements
  6. Fee Information
  7. Size & Uniform
  8. Medical
  9. Student Resources
  10. PTM Status
- Card: white, 16 px radius, 1 px `AppColors.divider`, subtle low-elevation shadow, 8 px horizontal and 8 px vertical internal padding.
- Icon tile: 48 x 48 px, 14 px radius, 12% tint of the existing item accent, outlined-style icon 26 px.
- Icon and label are vertically centered, with 8 px gap.
- Every card is a full-size tap target with InkWell ripple and a meaningful label semantic.
- Label may wrap at a slash boundary or natural word boundary to at most two lines.
- No card may be clipped, squashed, or display a tooltip instead of its visible label.

### Responsive Layout
- Narrow: `<520` logical px: 3 columns, 8 px gaps, 132 px row height.
- Medium: `>=520` and `<900`: 4 columns, 8 px gaps, 132 px row height.
- Wide: `>=900`: 5 columns, 8 px gaps, 132 px row height.
- Content is horizontally centered at a maximum width of 1120 px.
- Page body: 16 px left/right padding, 16 px top padding, 24 px bottom padding.
- 360 px, 390 px, 768 px, and 1280 px viewports must have no horizontal overflow or clipped text.
- Use `LayoutBuilder` constraints plus scrollable body. At text-scale 1.3 or above, preserve vertical scrolling and do not set fixed labels/rows that clip; grid cards may grow only as needed in the implementation.
- Footer remains fixed at the bottom, five equally sized cells, and is wrapped by `SafeArea(top:false)`. Bottom insets come from the safe-area inset, not extra hard-coded padding.

### Footer
- Exact items and icons: Home `home`, User `person`, Help `info`, Support `help`, Logout `logout`.
- English default labels use the exact title-case strings above; render the corresponding existing localized label when the active locale provides it.
- Home: navigate to Student Dashboard and remove the preceding routes, including direct-entry cases.
- User: open authenticated Student Profile (`AppRoutes.studentDashboardInfo`).
- Help: display existing `HelpMenuScreen` within the Student Menu; selected index = 2.
- Support: display existing `SupportScreen` within the Student Menu; selected index = 3.
- Logout: open the existing confirmation dialog with the Student Menu invocation using an explicit menu-specific cancel label. The cancel action is rendered as “Stay signed in”, closes the confirmation with a non-confirmed result, preserves the active page and existing session, and performs no logout/navigation. Confirm uses existing `AppState.logout`, routes to Login, and never navigates on cancel.
- If the shared dialog needs a parameter for this wording, add only an optional invocation-specific cancel label/variant and pass “Stay signed in” from this Student Menu invocation. Do not change the shared dialog default or add behavior for other role dashboards.
- Initial/menu state: Home is selected.
- When returning from User to the menu, reset the menu/selected state to Home unless another footer view was intentionally active.
- Footer icons and labels use white/82% white; selected item uses 100% white and a visible Material selected indicator/state. Do not use a new footer visual language.

---

## Interactions

| Control | Required behavior |
|---------|-------------------|
| Back | Pop prior route or fallback to Student Dashboard |
| Student Info | Push registered student profile destination |
| Attendance / Apply Leave | Push attendance destination; real records and leave form; no fabricated success |
| Exam Score | Push existing destination; show verified result or explicit capability-unavailable state |
| Student Diary | Push existing destination; show real authorized entries or loading/empty/error/retry |
| Achievements | Push existing destination; show real authorized data or capability unavailable |
| Fee Information | Push existing destination; show real fee data or capability unavailable |
| Size & Uniform | Push existing destination; show availability only if verified; no invented order action |
| Medical | Push existing destination; show verified authorized data or capability unavailable |
| Student Resources | Push existing destination; list published resources and open only valid attachments |
| PTM Status | Push existing destination; show actual records and backend-provided status |
| Home | Student Dashboard, reset the route stack |
| User | Authenticated Student Profile |
| Help | Existing help destination |
| Support | Existing support destination |
| Logout | Confirmation with “Stay signed in” cancel; cancel closes the dialog and preserves session/page; confirm uses existing logout flow |

Unsupported Exam Score, Achievements, Fee Information, Size & Uniform, Medical, and student resource upload are not operational controls unless a verified student-authorized API and route behavior already exist. Render explicit “not available” copy, not dummy values or success buttons.

---

## Copywriting Contract

| Element | Copy |
|---------|------|
| Profile error CTA | “Retry student profile” |
| Attendance error CTA | “Retry attendance” |
| Diary error CTA | “Retry student diary” |
| PTM error CTA | “Retry PTM status” |
| Resources error CTA | “Retry student resources” |
| Profile empty/unavailable | “Student profile unavailable.” This is not a no-record state and does not imply a fabricated student. |
| Attendance empty | “No attendance records are available.” |
| Diary empty | “No diary entries are available.” |
| PTM empty | “No PTM meetings are available.” |
| Resources empty | “No published resources are available.” |
| Error state | “Something went wrong. Please try again.” plus the destination-specific Retry action listed above |
| Unsupported capability | “{Capability} is not available for student accounts yet.” |
| Destructive confirmation | Logout: title “Confirm Logout”; body “Are you sure you want to log out?”; cancel “Stay signed in”; confirm “Yes, Logout” |

- Do not use the existing generic no-data localization key or equivalent generic empty copy in the Student Menu or directly related empty-state presentation.
- Use `AppLocalizations` for existing labels and shared loading/error copy where present. Add only missing destination-specific Student Menu strings to `lib/l10n/app_en.arb`, `app_hi.arb`, and `app_ta.arb`; generate existing `AppLocalizations` resources. Suggested keys are `staySignedIn`, `retryStudentProfile`, `retryAttendance`, `retryStudentDiary`, `retryPtmStatus`, `retryStudentResources`, `studentProfileUnavailable`, `noAttendanceRecordsAvailable`, `noDiaryEntriesAvailable`, `noPtmMeetingsAvailable`, and `noPublishedResourcesAvailable`. Any unsupported-capability copy must also be localized, but only if it is not already represented by an existing resource.
- Use destination-specific copy listed above rather than generic no-data copy. Profile unavailable is distinct from attendance, diary, PTM, or resource empty. Unsupported exam/achievement/fee/size-uniform/medical/upload capability remains a separate unavailable message.
- Retry must describe the failed action and never claim success before the request completes.
- Leave submission success may be shown only after the existing student-request API returns success.

---

## State Matrix

| State | Profile / Menu presentation |
|-------|------------------------------|
| Loading | Profile card shows progress; menu structure remains present and usable only after route binding is ready |
| Populated | Authenticated identity and 10 real navigation cards |
| Empty | Profile uses “Student profile unavailable.” Attendance, diary, PTM, and resources use only their destination-specific copy above; no generic no-data heading, fabricated rows, totals, or actions |
| Error | Destination/profile problem copy plus its specific Retry action; 401/403 follows existing auth/role handling |
| Unavailable | Explicit capability-unavailable copy for unsupported student features |
| Partial | A missing optional profile field is omitted, while available identity fields remain; no fallback fabricated data |
| Overflow | Scrollable body, 1120 px max content, no horizontal scroll |
| Long text | Two-line card labels ellipsize; profile detail lines ellipsize; footer labels remain one line |

---

## UI Considerations

Applicable state considerations resolved: 8 covered, 0 backstop, 0 unresolved

| Category | Element(s) | Status | Resolution / Reason |
|----------|------------|--------|---------------------|
| loading | profile card | ✅ covered | Circular/linear progress is explicit and accessible; no fake student row |
| empty | profile and supported destinations | ✅ covered | Profile uses unavailable copy; supported destination uses real no-record copy |
| error | profile and supported destinations | ✅ covered | Explain the failure and expose Retry; preserve existing auth handling |
| populated | profile and 10 cards | ✅ covered | Render only authenticated/profile and existing route data |
| partial | optional profile fields | ✅ covered | Omit missing fields without fabricated placeholders |
| overflow | menu grid, profile card, footer | ✅ covered | Constraint-based 3/4/5 columns; no horizontal overflow at locked widths |
| long-text | card labels, identity details, footer | ✅ covered | Centered 2-line card labels and ellipsized profile/detail text |
| unavailable | 5 unsupported data areas and resource upload | ✅ covered | Explicit not-yet-available state; no dummy operations or success |

---

## Registry Safety

| Registry | Blocks Used | Safety Gate |
|----------|-------------|-------------|
| Not applicable | No shadcn/third-party registry | not required |

---

## Accessibility and Verification

- Every menu card, back control, footer item, Retry, and logout confirmation action has a visible label and meaningful semantics.
- Visual touch targets: 48 x 48 dp minimum for icon buttons and footer cells; cards use their full grid extent.
- Selected footer item must expose a Material selected state and remain visibly distinct from inactive items.
- Preserve text scaling and screen-reader traversal. Do not rely on color alone for selected or unavailable states.
- Verify 360 px, 390 px, 768 px, and 1280 px logical widths; test text scale 1.3 and 2.0 where feasible.
- Verify no overflow exceptions and no clipped Student Services heading or menu labels.
- Verify exact footer selection/cancel behavior and that Logout cancel leaves session state unchanged.

---

## Checker Sign-Off

- [ ] Dimension 1 Copywriting: PASS
- [ ] Dimension 2 Visuals: PASS
- [ ] Dimension 3 Color: PASS
- [ ] Dimension 4 Typography: PASS
- [ ] Dimension 5 Spacing: PASS
- [ ] Dimension 6 Registry Safety: PASS
- [ ] Dimension 7 Inventory Provenance: PASS

**Approval:** pending
