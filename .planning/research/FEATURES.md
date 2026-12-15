# Feature Research: Student Menu

## Scope Baseline

The v1 scope is the exact set requested by the user: one back action, ten student menu entries, and five footer actions. No Feedback or Pick Up entries are included in the authenticated student menu.

## Expected Capabilities

| Capability | Expected behavior | Backend evidence / constraint |
|---|---|---|
| Back | Pop to the prior page; fall back to Student Dashboard for direct entry | Existing `navigateBack` helper and student dashboard route |
| Student Info | Show the authenticated student's profile | `GET /api/students/profile`, student role required |
| Attendance / Apply Leave | Show authorized attendance; submit a leave request and confirm only after server success | `GET /api/student-attendance` derives the student's identifiers; `POST /api/student-requests` is student-only |
| Exam Score | Show real results only if an authorized student endpoint exists | No student exam-results endpoint found |
| Student Diary | Show actual diary entries | `GET /api/diary/student` is scoped to the authenticated student |
| Achievements | Show actual student-specific awards | The available main-page achievements endpoint is public school content, not a student's awards |
| Fee Information | Show actual charges, payments, and balance only from an authorized fee API | No student fee endpoint found |
| Size & Uniform | Show available information; order only if a student-authorized order API exists | No student uniform-order endpoint found |
| Medical | Show authorized personal medical information only | Medical-event API routes are administrator-only; no student medical-record endpoint found |
| Student Resources | List published school resources and open valid attachments | `GET /api/school-resources` permits student reads; student resource creation is not supported |
| PTM Status | Show real PTM records and their backend-provided status | `GET /api/student-ptm` scopes results to the student's class/section and includes `status` |
| Home | Navigate to Student Dashboard | Existing student dashboard route |
| User | Navigate to Student Info/Profile | Existing student info route |
| Help | Open the existing Help destination | Existing `HelpMenuScreen` |
| Support | Open the existing Support destination | Existing `SupportScreen` |
| Logout | Ask for confirmation, use the existing `AppState.logout`, return to Login | Existing `confirmAndLogout` flow |

## Quality Expectations

- Every control has one deterministic action, a meaningful label, and a working target.
- Keep loading, error/retry, empty, and intentionally unavailable states distinct.
- Do not add a visible action for an operation that has no supported backend contract.
- Check layout at 360 px, 390 px, tablet, and desktop widths; keep labels readable and avoid horizontal overflow.
- Preserve existing roles, routes, authentication, and theme.
- Prefer standard Material controls and test screen-reader labels, contrast, text scaling, and touch targets before release.

## Explicitly Deferred

- Student exam data, individual awards, fees/payments, personal medical details, and uniform ordering until corresponding authenticated student APIs are verified.
- Student resource upload; the available attachment upload is not a student-authorized resource publication operation.
- Any Feedback or Pick Up menu item.
- Backend schema/API changes and redesigns outside the Student Menu flow.

## Sources

- Flutter accessibility: https://docs.flutter.dev/ui/accessibility
- Flutter adaptive-layout practices: https://docs.flutter.dev/ui/adaptive-responsive/best-practices
- Flutter navigation: https://docs.flutter.dev/ui/navigation
- OWASP API Security 2023, Broken Object Level Authorization: https://owasp.org/API-Security/editions/2023/en/0xa1-broken-object-level-authorization/
- Repository evidence: `lib/routes/app_routes.dart`, `lib/routes/app_router.dart`, `lib/screens/student/student_menu_screen.dart`, `lib/services/student_service.dart`, `lib/services/student_attendance_service.dart`, `lib/services/student_request_service.dart`, `lib/services/parent_observation_service.dart`, `lib/services/student_ptm_service.dart`, `lib/services/school_resource_service.dart`, and `backend/server.js`.

---
*Research scope: exact Student Menu actions and their existing student API contracts.*
