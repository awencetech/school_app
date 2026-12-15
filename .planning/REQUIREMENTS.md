# Requirements: Student Menu Completion

**Defined:** 2026-12-14
**Core Value:** Every visible Student Menu action must work, and student-specific information must never be fabricated or exposed from an unauthorized account.

## v1 Requirements

### Navigation

- [ ] **NAV-01**: Student can return to the previous page from the menu, or reach Student Dashboard when the menu has no previous route.
- [ ] **NAV-02**: Each of the ten menu cards opens its registered student destination.
- [ ] **NAV-03**: Home navigates to Student Dashboard even when the menu was opened outside MainShell.
- [ ] **NAV-04**: User opens the authenticated Student Profile page.
- [ ] **NAV-05**: Help and Support open their existing destinations from the menu footer.
- [ ] **NAV-06**: Logout asks for confirmation, preserves the session when canceled, and uses the existing logout flow to return to Login when confirmed.

### Student Data

- [ ] **DATA-01**: Student Info displays only the authenticated student's profile from the existing student-profile API.
- [ ] **DATA-02**: Attendance displays the authenticated student's real records and distinguishes loading, empty, and retryable error states.
- [ ] **DATA-03**: Apply Leave validates required dates/reason and reports submission success only after the existing student-request API confirms it.
- [ ] **DATA-04**: Student Diary displays actual authorized diary entries and handles no-record and API-error states.
- [ ] **DATA-05**: PTM Status displays actual meeting records and each record's backend-provided status.
- [ ] **DATA-06**: Student Resources lists actual published resources and opens a valid attachment; upload is offered only if an authorized resource-publication operation exists.
- [ ] **DATA-07**: Exam Score, Achievements, Fee Information, Size & Uniform, and Medical destinations show only verified student data or clearly state that the required student capability is unavailable.

### Safety and Presentation

- [ ] **SAFE-01**: Student Menu routes and student-specific API operations remain protected by the existing student-role and server-side authorization checks.
- [ ] **SAFE-02**: No menu action fabricates records, balances, medical details, upload/order success, or other backend outcomes.
- [ ] **UI-01**: The Student Menu preserves app branding and adapts without clipping or horizontal overflow at 360 px, 390 px, tablet, and desktop widths.
- [ ] **UI-02**: All 16 visible controls have readable labels, usable tap targets, deterministic behavior, and appropriate selected-state/safe-area behavior.
- [ ] **TEST-01**: Tests cover all ten menu destinations, all five footer actions, back fallback, confirmed/canceled logout, role access, real-data display contracts, and loading/error/empty states.

## v2 Requirements

Backend capabilities that were not found in the repository are deferred until the product/backend owners provide a verified API contract.

### Student Services

- **DATA-08**: Authenticated students can view actual exam results and marks.
- **DATA-09**: Authenticated students can view their own awards and achievements.
- **DATA-10**: Authenticated students can view fee details, confirmed payments, and outstanding balances.
- **DATA-11**: Authenticated students can view authorized personal medical information.
- **DATA-12**: Authenticated students can view uniform availability and submit an order.
- **DATA-13**: Authenticated students can upload resources if a student-authorized publication workflow is defined.

## Out of Scope

| Feature | Reason |
|---------|--------|
| Feedback or Pick Up menu entries | They are not visible in the requested Student Menu scope. |
| New backend endpoints, fields, or database collections | The user requires using existing contracts and explicitly prohibits inventing APIs. |
| Changes to other dashboards, role flows, or unrelated screens | Strict screen and role scope. |
| Authentication architecture changes | Preserve the current authentication and authorization model. |
| Commit or push | Explicitly prohibited for this task. |

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| NAV-01–NAV-06 | Phase 1 | Planned |
| DATA-01–DATA-07 | Phase 1 | Planned |
| SAFE-01–SAFE-02 | Phase 1 | Planned |
| UI-01–UI-02 | Phase 1 | Planned |
| TEST-01 | Phase 1 | Planned |

**Coverage:**
- v1 requirements: 18 total
- Mapped to phases: 18
- Unmapped: 0

---
*Requirements defined: 2026-12-14*
*Last updated: 2026-12-14 after initial scope definition*
