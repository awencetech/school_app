# Phase 1: Complete and verify the Student Menu - Research

**Researched:** 2026-12-14
**Domain:** Existing Flutter Student Menu, authenticated routes, and student services
**Confidence:** HIGH for repository behavior; MEDIUM for live-backend behavior, which was not exercised.

<user_constraints>
## User Constraints

### Locked Decisions
- Work only on the Student Menu flow and its directly related destinations/tests.
- Preserve existing authentication, role protection, routes, branding, and unrelated worktree changes.
- Keep exactly the back action, ten menu cards, and five footer actions; do not add Feedback or Pick Up.
- Use verified existing backend contracts only. Do not invent endpoints, database fields, data, or success outcomes.
- Keep unsupported student capabilities explicit and unavailable.
- Do not commit or push.

### the agent's Discretion
- Use current route, service, widget, theme, localization, and test patterns.
- Choose the smallest implementation and validation changes needed to meet the phase criteria.

### Deferred Ideas (OUT OF SCOPE)
- New backend support for exam results, individual achievements, student fees, personal medical details, uniform orders, or student resource publication/upload.
- Changes to other dashboards, role flows, authentication architecture, or unrelated screens.
</user_constraints>

<architectural_responsibility_map>
## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|--------------|----------------|-----------|
| Menu rendering and navigation | Client | — | `StudentMenuScreen` renders the authenticated menu and uses existing named routes. |
| Student record reads and leave requests | API/Backend | Client | Existing service classes make authenticated requests; backend derives/scopes the student identity and enforces roles. |
| Student-role route protection | Client | API/Backend | `AppRouteAccessGuard` controls navigation UX; backend authorization remains authoritative. |
| Published resource attachments | Client | API/Backend | Student reads are authorized; attachment targets come from returned school-resource records. |
</architectural_responsibility_map>

<research_summary>
## Summary

The current app already has a Student Menu implementation, route definitions, authenticated service abstractions, and focused widget tests. `AppRouter` maps all ten menu-card routes and the route-access guard restricts student routes to student accounts. The menu footer uses existing Student Dashboard, Student Info, Help, Support, and logout flows. Back navigation uses the prior route when available and a Student Dashboard fallback when opened standalone.

The backend supports authenticated student profile (`GET /api/students/profile`), attendance (`GET /api/student-attendance`), student requests (`POST /api/student-requests`), diary (`GET /api/diary/student`), PTM (`GET /api/student-ptm`), and published school-resource reads (`GET /api/school-resources`). Student identity is derived from the authenticated principal for personal records; PTM is scoped to the student's class/section. The PTM response includes status, which its destination should display. School-resource writes require admin/staff, so generic attachment upload must not be presented as student resource publication.

Repository inspection found no authenticated student APIs for exam results, personal achievements, fees/payments, personal medical information, or uniform ordering. Keep those destinations honest and unavailable rather than fabricating data or adding API contracts. The verified focused tests and analyzer already pass; full-suite results include five failures in unrelated areas, which should be reported and not repaired as part of this phase.

**Primary recommendation:** Preserve the existing architecture and use one focused verify/fix loop: confirm all menu/footer routes and states, show the PTM status from the existing response, keep unsupported actions explicit, and run the already passing focused tests plus analyzer.
</research_summary>

<standard_stack>
## Standard Stack

### Core
| Library/tool | Existing version/source | Purpose | Why |
|--------------|-------------------------|---------|-----|
| Flutter/Dart | Repository SDK constraint and installed Flutter SDK | Menu widgets and Flutter tests | Existing application stack; no upgrade needed. |
| Material 3 | Existing Flutter theme/widgets | Cards, icons, navigation and state UI | Preserves current UI system and app theme. |
| Provider | Existing dependency | `AppState` and widget access to services | Existing project state plumbing. |
| `http` | Existing dependency | Authenticated API service requests | Existing service contracts; do not add screen-level API calls. |

### Supporting
| Pattern | Purpose | When to Use |
|---------|---------|-------------|
| `LayoutBuilder`/available constraints | Responsive grid and bounded content | Choose columns from actual available width. |
| Existing `AppRoutes` and `AppRouter` | Correct destinations and role checks | Keep all menu navigation in the existing route system. |
| Existing service injection/fakes | Isolated widget tests | Inject services only at established test seams; do not hit live APIs in widget tests. |
| `SafeArea` | Protect footer controls from system insets | Keep footer actions visible on devices with bottom insets. |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Existing routes/services | New router or direct screen-level HTTP | Would change architecture, duplicate auth behavior, and widen scope. |
| Explicit unavailable UI | Placeholder/demo records or invented endpoints | Misleads students and violates the data-integrity constraint. |

**Installation:** None. No dependency changes are required.
</standard_stack>

<architecture_patterns>
## Architecture Patterns

### Data and navigation flow

```text
Authenticated StudentMenuScreen
  ├─ named route → AppRouter → student role guard → destination widget
  ├─ profile/feature widget → existing authenticated service → API endpoint
  │    └─ backend derives/authorizes student identity → actual records or error
  └─ unsupported capability → explicit unavailable state (no API call/fake data)
```

### Component responsibilities

| Component | Responsibility |
|-----------|----------------|
| `lib/screens/student/student_menu_screen.dart` | Student identity card, ten menu actions, footer, standalone back fallback and logout UI. |
| `lib/routes/app_router.dart` | Resolves existing student menu/destination routes. |
| `lib/routes/app_route_access_guard.dart` | Restricts relevant dashboard/menu routes to the student role. |
| Existing `lib/services/student_*_service.dart` files | Attach auth and make feature requests. |
| `backend/server.js` | Enforces endpoint role/identity scoping; source of truth for backend capability. |
| `test/student_menu_screen_navigation_test.dart` | Direct menu route, footer, back, logout, responsive and supported data behavior tests. |

### Patterns to preserve
- Use named `AppRoutes` constants rather than new route strings.
- Keep identity and API authorization derived from `AppState`/server auth; do not trust a student ID passed from UI as authorization.
- Keep loading, empty, retryable error, and unavailable states separate.
- Only show leave-request success after a successful API response.
- Reuse existing logout confirmation and `AppState.logout`; a menu-specific label must not alter other role flows.

### Anti-patterns to avoid
- Adding unsupported student routes/endpoints or calling admin-only operations from a student menu.
- Treating public school achievement content as individual awards.
- Treating generic attachment upload or admin/staff school-resource writes as student resource publication.
- Marking taps as order/payment/leave success before a backend-confirmed response.
- Repairing unrelated full-suite failures during this phase.
</architecture_patterns>

<dont_hand_roll>
## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Student identity authorization | Client-selected student IDs | Existing auth context and backend identity scoping | Prevents cross-student data access. |
| API auth | Token/header construction in menu widgets | Existing authenticated service helpers | Preserves current auth and error behavior. |
| Navigation | New route names or direct screen stacks | Existing `AppRoutes`, `AppRouter`, and back helper | Maintains guard behavior and navigation consistency. |
| Logout | A parallel logout/session-clearing implementation | Existing confirmation and `AppState.logout` flow | Avoids role-specific auth regressions. |
| Unsupported service data | Demo values or silent empty success | Explicit unavailable state | No backend contract exists for those capabilities. |

**Key insight:** The menu is an integration surface over existing services and routes, not a reason to create a parallel API/auth/navigation architecture.
</dont_hand_roll>

<common_pitfalls>
## Common Pitfalls

### Pitfall 1: Route works only inside MainShell
**What goes wrong:** Footer navigation or back becomes a no-op when the menu is pushed directly.
**How to avoid:** Keep explicit Student Dashboard fallbacks and test standalone entry.
**Warning signs:** Standalone back leaves the screen unchanged, or footer actions have no navigator route.

### Pitfall 2: Client-only role checks
**What goes wrong:** A student can access another role's route/API or a record chosen by a supplied ID.
**How to avoid:** Preserve `AppRouteAccessGuard` and server-side authorization/identity scoping.
**Warning signs:** Student route/API tests succeed when a different role or ID is substituted.

### Pitfall 3: Unsupported capability presented as live
**What goes wrong:** Missing endpoints are replaced by fake data, success messages, or generic upload/order affordances.
**How to avoid:** Keep each unavailable destination explicit and link no fake operation.
**Warning signs:** UI presents fees, medical details, marks, personal awards, uniform orders, or resource publication without an authorized source.

### Pitfall 4: Broad test failures trigger unrelated changes
**What goes wrong:** Unrelated pre-existing suite failures expand the menu scope.
**How to avoid:** Run focused Student Menu tests first; report the five known unrelated failures and do not modify their modules.
**Warning signs:** A planned task changes school-content, staff dashboard, profile-card, or admin ID behavior.
</common_pitfalls>

<code_examples>
## Code Examples

Use the existing patterns rather than introducing new examples or APIs:
- `StudentMenuScreen` routes use `AppRoutes` constants and `navigateBack` with `AppRoutes.studentDashboard` as fallback.
- `StudentService.getCurrentProfile` uses the existing bearer-authenticated student profile request.
- `StudentPtmService` reads `/api/student-ptm`; the response model's backend `status` is surfaced by the PTM destination.
- `SchoolResourceService` reads `/api/school-resources`; backend POST/PUT/DELETE are restricted to admin/staff.
</code_examples>

<sota_updates>
## State of the Art

No new framework or version adoption is warranted for a screen-scoped change. Use current Flutter responsive layout and accessibility guidance already captured in `.planning/research/STACK.md`; do not upgrade Flutter, Dart, Material, or dependencies.
</sota_updates>

<open_questions>
## Open Questions (RESOLVED)

1. **Live student-account verification**
   - Resolution: Repository-level endpoint authorization and widget behavior are verified. Live credentials/deployment connectivity are unavailable in this phase, so the live-account check is explicitly deferred to the release checklist in `01-VALIDATION.md`; it is not a planning blocker.

2. **Unsupported student capabilities**
   - Resolution: No student-authorized endpoint was found for the listed capabilities during backend inspection. Adding any future contract is a separate out-of-scope product/backend change; retain explicit unavailable states until such a contract is documented and verified.
</open_questions>

<sources>
## Sources

### Primary: Repository evidence
- `lib/screens/student/student_menu_screen.dart` — menu actions, footer and profile state.
- `lib/routes/app_router.dart` and `lib/routes/app_route_access_guard.dart` — route resolution and role restrictions.
- `lib/services/student_service.dart`, `student_attendance_service.dart`, `student_request_service.dart`, `parent_observation_service.dart`, `student_ptm_service.dart`, and `school_resource_service.dart` — authenticated service requests.
- `backend/server.js` — `/api/student-ptm` (784), `/api/student-requests` (1020), `/api/diary/student` (1679), `/api/student-attendance` (3456), `/api/school-resources` (5992), `/api/students/profile` (7478).
- `test/student_menu_screen_navigation_test.dart` and `test/logout_confirmation_dialog_test.dart` — direct behavior coverage.

### Secondary: Project research
- `.planning/research/ARCHITECTURE.md`, `.planning/research/FEATURES.md`, `.planning/research/STACK.md`, `.planning/research/PITFALLS.md`.

### Confidence
- API role and identity rules: HIGH — server route handlers inspected.
- Menu navigation and test behavior: HIGH — current routes/tests inspected and focused tests run.
- Live network/data behavior: MEDIUM — not exercised against a deployed backend.
</sources>

<validation_architecture>
## Validation Architecture

### Commands
| Purpose | Command | Current evidence |
|---------|---------|------------------|
| Focused menu/destination/auth/logout/resource suite | `flutter test test/student_menu_screen_navigation_test.dart test/student_fee_navigation_test.dart test/student_resources_navigation_test.dart test/logout_confirmation_dialog_test.dart test/auth_route_regression_test.dart` | Passed: 32 tests. |
| StudentInfo unauthenticated state | `flutter test test/widget_test.dart --plain-name "StudentInfoScreen shows an unavailable state without an authenticated student"` | Passed: 1 test. |
| Static analysis | `flutter analyze` | Passed: no issues found. |
| Full regression suite | `flutter test` | Ran; five failures remain in unrelated school-content, staff-dashboard, profile-card, admin-create-ID, and responsive-grid tests. |

### Required behavior coverage
- Confirm all ten menu routes; all five footer actions; back pop and direct-entry fallback.
- Confirm logout cancellation preserves the authenticated state and confirmation uses existing logout to reach Login.
- Confirm student-route role guard and profile loading/error/retry behavior.
- Confirm responsive overflow checks at 360, 390, 768, and 1280 logical pixels.
- Confirm resource destination service integration and PTM's backend-provided status.
- Confirm unsupported destinations do not fabricate records or success actions.
- Manual release check remains necessary for actual backend connectivity/data, on-device safe-area appearance, accessibility semantics, and large text scaling.

### Baseline failures

The most recent full `flutter test` run ended with five unrelated failures: a missing school-content success snackbar, staff dashboard item-count mismatch, `StaffProfileCard` fit expectation, missing AdminCreateId text, and a school-content responsive-grid index error. These are outside this phase; report rather than alter them.
</validation_architecture>

<metadata>
## Metadata

**Research scope:** Existing Student Menu routes/services, backend authorization, focused tests, responsive behavior, and validation strategy.
**Standard stack confidence:** HIGH — dependencies and patterns are already in the repository.
**Architecture confidence:** HIGH — route handlers and app routing/guard were inspected.
**Pitfall confidence:** HIGH — failure modes are tied to the user's data/auth constraints.
**Research date:** 2026-12-14
**Valid until:** 2027-01-13, unless backend contracts or route architecture change.
</metadata>

---

*Phase: 01-complete-and-verify-the-student-menu*
*Research completed: 2026-12-14*
*Ready for planning: yes*
