# Phase 1: Complete and verify the Student Menu - Context

**Gathered:** 2026-12-14
**Status:** Ready for planning
**Source:** PRD Express Path (.planning/REQUIREMENTS.md)

<domain>
## Phase Boundary

Complete and verify only the authenticated Student Menu flow: header back action, ten menu cards, and five footer actions. Preserve the existing route/auth architecture and use existing authenticated student services. Directly related student destinations and tests may be changed only as needed for those visible menu actions. Do not change unrelated screens, dashboards, modules, or backend behavior.

</domain>

<decisions>
## Implementation Decisions

### Navigation
- **Locked:** NAV-01 — Back returns to the previous route or Student Dashboard when the menu has no previous route.
- **Locked:** NAV-02 — All ten menu cards open their existing registered student destinations.
- **Locked:** NAV-03 — Home opens Student Dashboard even when the menu was opened outside MainShell.
- **Locked:** NAV-04 — User opens the authenticated Student Profile page.
- **Locked:** NAV-05 — Help and Support open their existing destinations.
- **Locked:** NAV-06 — Logout confirms before action; cancel preserves the session, while confirmation uses existing logout and returns to Login.

### Student data
- **Locked:** DATA-01 — Student Info shows only the authenticated student's profile using the existing student-profile API.
- **Locked:** DATA-02 — Attendance shows real authorized records with loading, empty, and retryable error states.
- **Locked:** DATA-03 — Leave validates required dates/reason and reports success only after the existing student-request API confirms it.
- **Locked:** DATA-04 — Student Diary displays actual authorized entries and handles empty/error states.
- **Locked:** DATA-05 — PTM Status displays actual meeting records and backend-provided status.
- **Locked:** DATA-06 — Resources lists actual published resources and supports valid existing attachment actions; offer upload only if an authorized student publication operation exists.
- **Locked:** DATA-07 — Exam Score, Achievements, Fee Information, Size & Uniform, and Medical show verified student data only when supported; otherwise clearly identify the missing student capability.
- **Locked:** No endpoint, database field, record, balance, personal medical detail, order, upload, or successful operation may be invented.

### Safety, UI, and verification
- **Locked:** SAFE-01 — Preserve existing student-role route protection and server-side authorization.
- **Locked:** SAFE-02 — Do not fabricate records or report success without backend confirmation.
- **Locked:** UI-01 — Preserve branding and support 360 px, 390 px, tablet, and desktop widths without clipping or horizontal overflow.
- **Locked:** UI-02 — The exact 16 visible controls have readable labels, usable targets, deterministic actions, selected state where applicable, and safe-area behavior.
- **Locked:** TEST-01 — Tests cover ten menu destinations, five footer actions, back fallback, canceled/confirmed logout, role access, real-data contracts, and loading/error/empty states.
- **Locked:** Exclude Feedback and Pick Up.
- **Locked:** Do not commit or push.

### the agent's Discretion
- Choose the smallest implementation and test structure consistent with existing project patterns.
- Reuse existing route/service/theme/localization helpers; do not add dependencies or alter authentication architecture.
- If an existing behavior conflicts with a locked requirement, prefer the locked requirement without expanding scope.

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Scope and decisions
- `.planning/PROJECT.md` — project boundaries, constraints, and verified backend capabilities.
- `.planning/REQUIREMENTS.md` — locked v1 requirements and deferred backend-dependent features.
- `.planning/ROADMAP.md` — Phase 1 goal and measurable success criteria.
- `.planning/research/SUMMARY.md` — synthesized source and ecosystem findings.
- `.planning/research/ARCHITECTURE.md` — existing route/service/auth boundaries.
- `.planning/research/FEATURES.md` — exact menu actions and backend evidence.
- `.planning/research/STACK.md` — existing Flutter/Dart patterns and test guidance.

### Existing implementation and authorization
- `lib/screens/student/student_menu_screen.dart` — Student Menu and footer actions.
- `lib/routes/app_router.dart` — route resolution.
- `lib/routes/app_route_access_guard.dart` — student-role route protection.
- `lib/services/student_service.dart` — authenticated student profile service.
- `lib/services/student_attendance_service.dart` — authenticated student attendance service.
- `lib/services/student_request_service.dart` — student leave/request operation.
- `lib/services/parent_observation_service.dart` — student diary service.
- `lib/services/student_ptm_service.dart` — student PTM service.
- `lib/services/school_resource_service.dart` — published school-resource reads.
- `backend/server.js` — actual endpoint behavior, identity scoping, and role authorization.

</canonical_refs>

<specifics>
## Specific Ideas

- Keep all ten menu cards and all five footer items present, with no added menu entries.
- The footer destinations must work even when Student Menu is outside MainShell.
- Keep unavailable capabilities distinguishable from loading, empty, and API error states.
- Backend inspection found no student-authorized endpoints for exam results, individual achievements, student fees, personal medical records, uniform ordering, or student resource publication/upload.
- Reuse current service interfaces and inject fakes only at test boundaries.

</specifics>

<deferred>
## Deferred Ideas

- Add student-authorized APIs for exam results, individual achievements, fees/payments, personal medical information, uniform ordering, or resource publication only after a verified backend contract is supplied.
- Changes to other dashboards, role flows, backend schema, authentication architecture, or unrelated screens.

</deferred>

---

*Phase: 01-complete-and-verify-the-student-menu*
*Context gathered: 2026-12-14 via PRD Express Path*
