---
phase: 01-complete-and-verify-the-student-menu
plan: 02
subsystem: ui
tags: [flutter, student-data, attendance, diary, ptm, resources, widget-tests]

requires:
  - phase: 01-complete-and-verify-the-student-menu
    provides: "Student Menu route and authenticated profile/navigation foundation from plan 01-01."
provides:
  - Exact empty-state copy for diary, PTM, and published resources.
  - Testable diary service seam without changing its authenticated endpoint or record contract.
  - Valid-resource URL gating so invalid/missing attachments are not presented as tappable files.
  - Loading, empty, retry/error, order, and confirmed leave submission assertions for supported destinations.
affects: [01-03]

actuals:
  tokens: 9000
  tasks: 2
  commits: 0

tech-stack:
  added: []
  patterns:
    - "Inject existing services in widget tests; do not mock or replace production API behavior."
    - "Only show an attachment action when the normalized URL is an HTTP(S) URL with a host."

key-files:
  created: []
  modified:
    - lib/screens/student/student_diary_page.dart
    - lib/screens/student/student_ptm_page.dart
    - lib/screens/student/student_resources_page.dart
    - test/student_menu_screen_navigation_test.dart
    - test/student_resources_navigation_test.dart

key-decisions:
  - "Keep the diary API contract unchanged: it returns a single authenticated entry for the selected date, so no client-side list or ordering was invented."
  - "Attendance and PTM already preserve service-return order and exact attendance empty copy; tests were added without changing their production records."
  - "Missing or malformed resource attachments render as unavailable and cannot be opened."

patterns-established:
  - "Completer-backed service fakes prove loading and pending states before resolving the response."
  - "Leave-request success is asserted only after the injected service future completes."

requirements-completed: [DATA-02, DATA-03, DATA-04, DATA-05, DATA-06, SAFE-02, UI-01, UI-02, TEST-01]

coverage:
  - id: D1
    description: "Attendance and leave preserve service row order, expose empty/error/retry states, and report success only after confirmed completion."
    requirement: DATA-02
    verification:
      - kind: automated_ui
        ref: "test/student_menu_screen_navigation_test.dart attendance and leave cases"
        status: pass
    human_judgment: false
  - id: D2
    description: "Diary displays a single authenticated service record for its selected date, with loading, empty, error/retry, and populated states."
    requirement: DATA-04
    verification:
      - kind: automated_ui
        ref: "test/student_menu_screen_navigation_test.dart diary loading/empty/error/populated cases"
        status: pass
    human_judgment: false
  - id: D3
    description: "PTM rows preserve backend order and statuses with loading, empty, and retryable error states."
    requirement: DATA-05
    verification:
      - kind: automated_ui
        ref: "test/student_menu_screen_navigation_test.dart PTM loading/empty/order/status/error cases"
        status: pass
    human_judgment: false
  - id: D4
    description: "Published resources preserve service order and only valid record-scoped attachments expose an open action."
    requirement: DATA-06
    verification:
      - kind: automated_ui
        ref: "test/student_resources_navigation_test.dart"
        status: pass
    human_judgment: false
  - id: D5
    description: "Supported destination behavior is exercised on Flutter widgets; live account data and physical-device accessibility remain unverified."
    requirement: SAFE-02
    verification: []
    human_judgment: true
    rationale: "Fakes cannot validate a deployed backend account, OS safe areas, or screen-reader behavior."

duration: not-tracked
completed: 2026-12-14
status: complete
---

# Phase 1 Plan 02: Supported student data states summary

**Supported attendance, leave, diary, PTM, and published-resource screens now have explicit state and attachment behavior verified against existing service seams.**

## Performance

- **Duration:** Not tracked.
- **Started:** 2026-12-14
- **Completed:** 2026-12-14
- **Tasks:** 2
- **Files modified:** 5

## Accomplishments

- Added loading, empty, retry/error, distinct-row order, and pending/confirmed leave assertions using injected service fakes.
- Updated diary, PTM, and resource empty-state copy to the planned exact wording.
- Added diary service injection for tests while preserving the existing authenticated one-record-per-date endpoint.
- Prevented malformed/missing resource URLs from exposing an attachment action; verified valid attachment actions remain tied to their own resource card.

## Task Commits

None. Commits and pushes are explicitly prohibited by the user.

## Files Created/Modified

- `lib/screens/student/student_diary_page.dart` - Existing service injection seam and exact diary empty copy.
- `lib/screens/student/student_ptm_page.dart` - Exact PTM empty copy.
- `lib/screens/student/student_resources_page.dart` - Exact resource empty copy and valid attachment gating.
- `test/student_menu_screen_navigation_test.dart` - Attendance/leave/diary/PTM state assertions.
- `test/student_resources_navigation_test.dart` - Resource loading, error/retry, exact empty copy, and attachment assertions.

## Decisions Made

- The diary endpoint used by the student page returns one record for a selected date; the UI and tests preserve that contract instead of inventing a list endpoint or sorting behavior.
- Attendance and PTM already retained service order and backend rows; focused tests now guard this behavior.

## Deviations from Plan

- `student_attendance_page.dart` did not require a production edit: its existing implementation already met the planned empty copy, service-return order, and confirmed leave submission behavior. Tests were added to lock those contracts.
- The plan's aggregate command including the entire `test/widget_test.dart` file reports three unrelated pre-existing failures. The Student Menu and resource suites pass separately; the StudentInfo unauthenticated selector passes.

**Impact:** No API, model, authentication, or backend changes; no unrelated failures were modified.

## Issues Encountered

- An initial diary populated-state assertion targeted the last row in a scrollable list. It was changed to assert the visible diary-record heading; the focused suite then passed.
- The aggregate widget command continues to fail only in unrelated `widget_test.dart` cases: `StaffProfileCard contains the full photo without a blue strip`, `AdminCreateIdScreen actions wrap on narrow browser widths`, and `SchoolContentManagementScreen arranges leadership cards in a responsive grid`.

## User Setup Required

None.

## Next Phase Readiness

Wave 2 focused tests and `flutter analyze` pass. Continue to Wave 3 for unsupported capability copy, accessibility/text-scale checks, and final focused/full-suite reporting. Live backend and physical-device checks remain manual.

---
*Phase: 01-complete-and-verify-the-student-menu*
*Completed: 2026-12-14*
