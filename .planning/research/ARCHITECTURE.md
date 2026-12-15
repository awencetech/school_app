# Architecture Research: Student Menu

## Context

This is a scoped change to an existing Flutter client and Node.js API. Keep the current authentication, service, and named-route architecture; do not introduce new endpoints or replace routing as part of this screen task.

## Integration Guidance

- Keep the Student Menu as a presentation/navigation surface. Continue using the existing `AppState`, `StudentService`, `AuthHeaders`, feature services, and `AppRouter`.
- Route menu entries through the established `AppRoutes` constants. The app already applies `AppRouteAccessGuard` to student-dashboard routes; retain that guard and test authorization at the route/API boundary.
- Use the authenticated user's token and server-derived student identity for private records. Do not trust a student ID supplied by the UI as an authorization control.
- Treat backend authorization as authoritative. The existing attendance handler resolves student identifiers from the authenticated identity; the PTM handler filters by the authenticated student's class/section; the student profile endpoint returns the authenticated profile.
- Reuse currently supported APIs: student profile (`GET /api/students/profile`), attendance (`GET /api/student-attendance`), leave request (`POST /api/student-requests`), diary (`GET /api/diary/student`), PTM (`GET /api/student-ptm`), and school-resource reads (`GET /api/school-resources`).
- For resources, show published records and open valid attachments through the existing download/open behavior. Although attachment upload exists, no student-authorized resource creation endpoint was found; do not offer upload as a student resource action.
- For exam results, individual achievements, student fees, student medical records, and uniform ordering, keep the destination truthful and unavailable until an authorized backend capability is verified. Public school achievements and administrator-only medical event endpoints are not substitutes for a student's personal records.
- Keep loading, error/retry, empty, and unavailable states distinct. A successful leave request requires the service to receive a successful backend response; never infer success from a tap.

## Build Order

1. Verify existing routes, service contracts, and server-side authorization.
2. Wire the menu and footer to the existing destinations without changing auth architecture.
3. Keep supported destination behavior backed by existing services and label unsupported capabilities honestly.
4. Verify route behavior, back stack, logout, role denial, responsive layout, and data states with tests.

## Sources

- Flutter app architecture: https://docs.flutter.dev/app-architecture
- Flutter navigation and routing: https://docs.flutter.dev/ui/navigation
- OWASP API Security 2023, API1 Broken Object Level Authorization: https://owasp.org/API-Security/editions/2023/en/0xa1-broken-object-level-authorization/
- Repository evidence: `lib/routes/app_router.dart`, `lib/routes/app_route_access_guard.dart`, `lib/services/student_service.dart`, `lib/services/student_attendance_service.dart`, `lib/services/student_request_service.dart`, `lib/services/parent_observation_service.dart`, `lib/services/student_ptm_service.dart`, `lib/services/school_resource_service.dart`, and the corresponding handlers in `backend/server.js`.

---
*Research scope: Student Menu destinations and direct API/navigation contracts only.*
