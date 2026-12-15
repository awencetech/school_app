---
phase: 01-complete-and-verify-the-student-menu
plan: 01
subsystem: ui
tags: [flutter, navigation, authentication, logout, widget-tests]

requires: []
provides:
  - Verified back, ten-card, five-footer, and logout behavior for Student Menu.
  - Authenticated student-profile loading, error, retry, and sparse-data behavior.
  - Responsive menu layout assertions at 360, 390, 768, and 1280 logical pixels.
affects: [01-02, 01-03]

actuals:
  tokens: 12000
  tasks: 2
  commits: 0

tech-stack:
  added: []
  patterns:
    - Optional logout-cancel copy is passed only by the Student Menu invocation.
    - Student profile data is fetched from authenticated AppState credentials.

key-files:
  created: []
  modified:
    - lib/screens/student/student_menu_screen.dart
    - lib/widgets/dashboard_bottom_nav.dart
    - lib/widgets/logout_confirmation_dialog.dart
    - test/student_menu_screen_navigation_test.dart
    - test/logout_confirmation_dialog_test.dart

key-decisions:
  - "Keep the existing authenticated route guard and named destinations; standalone Home and Back use registered Student Dashboard routes."
  - "Retain the shared logout dialog default while using Student Menu-specific cancel wording."
  - "Do not use constructor-supplied identity fields as authenticated profile data."

patterns-established:
  - "Inject profile services in widget tests to verify authenticated loading and retry states without live requests."
  - "Reset footer selection after the User route returns."

requirements-completed: [NAV-01, NAV-02, NAV-03, NAV-04, NAV-05, NAV-06, DATA-01, SAFE-01, UI-01, UI-02, TEST-01]

coverage:
  - id: D1
    description: "Back, ten menu cards, five footer actions, and logout confirmation use their required routes and preserve cancellation."
    requirement: NAV-01
    verification:
      - kind: automated_ui
        ref: "flutter test test/student_menu_screen_navigation_test.dart test/logout_confirmation_dialog_test.dart test/auth_route_regression_test.dart"
        status: pass
    human_judgment: false
  - id: D2
    description: "Profile display is authenticated, retryable, and does not invent identity fields."
    requirement: DATA-01
    verification:
      - kind: automated_ui
        ref: "test/student_menu_screen_navigation_test.dart profile loading/error/sparse/unauthenticated cases"
        status: pass
      - kind: automated_ui
        ref: "flutter test test/widget_test.dart --plain-name \"StudentInfoScreen shows an unavailable state without an authenticated student\""
        status: pass
    human_judgment: false
  - id: D3
    description: "Student Menu grid and footer fit the four locked viewport widths without overflow."
    requirement: UI-02
    verification:
      - kind: automated_ui
        ref: "test/student_menu_screen_navigation_test.dart responsive viewport cases"
        status: pass
    human_judgment: true
    rationale: "Automated viewport checks do not replace device safe-area, screen-reader, and physical text-scale review."

duration: not-tracked
completed: 2026-12-14
status: complete
---

# Phase 1 Plan 01: Student Menu navigation and profile summary

**The Student Menu's 16 controls now have verified route, back, footer, profile, and logout behavior with responsive viewport checks.**

## Performance

- **Duration:** Not tracked; execution resumed from an earlier context.
- **Started:** 2026-12-14 (phase execution state)
- **Completed:** 2026-12-14
- **Tasks:** 2
- **Files modified:** 5

## Accomplishments

- Verified all ten menu cards and five footer actions, including Back to the prior route and standalone dashboard fallback.
- Confirmed logout cancellation leaves the session and menu intact; confirmation uses the existing logout flow.
- Hardened authenticated profile states and verified responsive layout at four widths.
- Removed Feedback and Pick Up from both normal and embedded legacy menu presentations.

## Task Commits

None. Commits and pushes are explicitly prohibited for this work.

## Files Created/Modified

- `lib/screens/student/student_menu_screen.dart` - Student Menu routes, profile states, exact menu inventory, and responsive grid.
- `lib/widgets/dashboard_bottom_nav.dart` - Optional menu-specific logout cancel-label plumbing.
- `lib/widgets/logout_confirmation_dialog.dart` - Optional cancel label with existing default preserved.
- `test/student_menu_screen_navigation_test.dart` - Menu, navigation, profile, role, logout, and responsive assertions.
- `test/logout_confirmation_dialog_test.dart` - Logout cancellation and confirmation behavior.

## Decisions Made

- Preserved existing route and authentication architecture.
- Kept logout cancel-label customization optional so other role footers retain their current wording.
- Profile identity continues to come only from the authenticated student service response.

## Deviations from Plan

None. The explicit no-commit/no-push policy was preserved.

## Issues Encountered

- The phase plan checker was previously accepted as inconclusive because it treated planned outputs as current-code gaps; no successful checker pass is claimed.

## User Setup Required

None.

## Next Phase Readiness

Wave 1 verification is complete. Wave 2 can proceed with authenticated attendance, leave, diary, PTM, and published-resource state contracts.

---
*Phase: 01-complete-and-verify-the-student-menu*
*Completed: 2026-12-14*
