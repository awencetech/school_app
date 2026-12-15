# Student Menu Completion

## What This Is

This is a focused improvement to the authenticated Student Menu in the existing Flutter school app. It makes the menu's visible student destinations and five footer actions usable, displays only verified student or school data, and refreshes the screen's layout while preserving the application's established branding.

## Core Value

Every visible Student Menu action must work, and student-specific information must never be fabricated or exposed from an unauthorized account.

## Requirements

### Validated

(None yet — this work has not shipped and been confirmed valuable.)

### Active

- [ ] The back arrow, ten menu entries, and five footer actions have correct, tested behavior.
- [ ] Student-facing pages use authenticated, role-protected APIs for supported real data and clearly identify unavailable backend capabilities.
- [ ] The Student Menu is responsive and accessible at mobile, tablet, and desktop widths without changing unrelated screens.
- [ ] Loading, error, empty, retry, logout-confirmation, and role-protection behavior are verified.

### Out of Scope

- Changes to other role dashboards, unrelated routes, modules, or screens — the request is strictly limited to the Student Menu flow.
- Feedback or Pick Up entries in the Student Menu — they are not among the visible items in scope.
- New or invented API endpoints, fabricated records, or payment/order actions unsupported by the existing backend.
- Authentication architecture changes, commits, or pushes during this task.

## Context

- Existing project: Flutter/Dart client with a Node.js backend and authenticated API services.
- The requested surface is the student menu only: header back action, ten menu cards, and five bottom-navigation actions.
- Existing local edits are present in student menu pages/tests and in unrelated admin pages. Preserve all pre-existing work and avoid reverting it.
- Relevant current backend capabilities include authenticated student profile, attendance, leave-request creation, diary, PTM, and school-resource reads. Exam results, student-specific achievements, student fee details, student medical information, and uniform ordering require explicit backend verification before being presented as supported.
- Completion is measured by real route/action verification, honest unsupported-feature states, responsive widget tests, targeted Flutter tests, and `flutter analyze`.

## Constraints

- **Scope**: Change only the Student Menu experience and its directly related tests; avoid unrelated app features.
- **Data integrity**: Use only existing authenticated APIs and actual authorized records; do not invent endpoints, database fields, or successful outcomes.
- **Compatibility**: Preserve the existing Flutter app's routing, authentication, and visual theme.
- **Repository safety**: Preserve existing uncommitted changes and do not commit or push.

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| Verify endpoint support before enabling student actions | Prevents misleading UI and fabricated records | Existing authenticated services are reused; unsupported student capabilities remain explicitly unavailable. |
| Keep the implementation and verification limited to the Student Menu flow | Explicit user scope boundary | The existing menu and directly related PTM status display/tests are the only feature work; unrelated pre-existing edits are preserved. |
| Leave unsupported operations clearly unavailable until the backend supports them | No endpoint or field should be inferred | No new backend endpoint or data field was introduced. |

---
*Last updated: 2026-12-14 after initial project scoping*
