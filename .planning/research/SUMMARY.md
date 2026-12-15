# Research Summary: Student Menu Completion

**Date:** 2026-12-14
**Scope:** Authenticated Student Menu: header back action, ten menu cards, and five footer actions.

## Findings

- Preserve the existing Flutter/Dart app, named routes, `AppState`, authenticated service abstractions, localization, and theme. No dependencies or authentication-architecture changes are needed.
- The server already supports student profile, attendance, leave requests, diary, PTM, and school-resource reads. Existing service and backend authorization behavior must remain the source of truth; private student identifiers must be resolved from authenticated identity, not trusted from UI input.
- PTM responses include a backend-provided status. The Student Menu's PTM destination should show that status alongside actual meeting records.
- No authenticated student capability was found for exam results, individual achievements, fees/payments, personal medical details, uniform orders, or student resource publication/upload. These destinations must remain honest and unavailable until a verified contract exists. Existing public school achievements, administrator medical event routes, and generic attachment upload are not substitutes.
- Use width constraints for responsive behavior; preserve a scrollable, safe-area-aware layout and existing navigation semantics. Validate 360 px, 390 px, tablet, desktop, text scaling, and accessibility behavior.
- Keep loading, error/retry, empty, and unavailable states distinct. Leave/report success only after backend confirmation.
- Verify all 16 controls, standalone menu entry, student-role restrictions, back behavior, canceled/confirmed logout, supported data paths, and regressions with focused Flutter tests plus `flutter analyze`.

## Scope Decisions

1. Keep all work within the Student Menu flow and its directly related destinations/tests.
2. Do not invent backend APIs, records, fields, balances, or operation success.
3. Keep unsupported destinations navigable but explicitly unavailable; defer backend-dependent capabilities to a later milestone.
4. Preserve all pre-existing worktree edits and do not commit or push.

## Sources

- [`ARCHITECTURE.md`](./ARCHITECTURE.md)
- [`FEATURES.md`](./FEATURES.md)
- [`PITFALLS.md`](./PITFALLS.md)
- [`STACK.md`](./STACK.md)
- Repository evidence: `lib/routes/app_router.dart`, `lib/routes/app_route_access_guard.dart`, existing student services and destination screens, and `backend/server.js`.
