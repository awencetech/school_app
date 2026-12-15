# Roadmap: Student Menu Completion

## Milestone: v1 — Student Menu Completion

**Goal:** Deliver a polished Student Menu whose visible controls have correct navigation and safe, verified student-data behavior without changing unrelated screens or backend contracts.

### Phase 1: Complete and verify the Student Menu

**Goal:** Make the back action, ten menu cards, and five footer actions reliable; use only supported authenticated student data; and validate the responsive screen and its failure states.

**Requirements:** NAV-01–NAV-06, DATA-01–DATA-07, SAFE-01–SAFE-02, UI-01–UI-02, TEST-01

**Plans:** 3 plans

Plans:
**Wave 1**
- [x] 01-01-PLAN.md — Trace and harden 16-control menu/navigation/logout behavior

**Wave 2** *(blocked on Wave 1 completion)*
- [ ] 01-02-PLAN.md — Harden supported authenticated data and exact state contracts *(executing)*

**Wave 3** *(blocked on Wave 2 completion)*
- [ ] 01-03-PLAN.md — Close unsupported capability and final responsive/accessibility verification

**Cross-cutting constraints:** <!-- gsd-generated -->
- All 16 controls have distinct non-overlapping targets and accessible labels.

**Success Criteria:**
1. All ten menu cards and five footer actions reach their correct destinations; the back arrow returns to the previous route or Student Dashboard when opened standalone.
2. Student profile, attendance, leave, diary, PTM status, and school resources use existing authenticated services and expose loading, empty, error/retry, and confirmed-success behavior as appropriate.
3. Unsupported exam, award, fee, medical, uniform-order, and student-resource-upload capabilities are clearly identified without fabricated records or success messages.
4. Existing route and backend authorization remain in force; student data is not selected by trusting a client-supplied student identity.
5. Logout cancellation preserves the session; confirmation uses the existing logout flow and returns to Login.
6. The menu remains readable, safe-area-aware, and free of horizontal overflow at 360 px, 390 px, tablet, and desktop widths.
7. Focused tests cover all visible controls and relevant navigation/data states; `flutter analyze` passes, and any unrelated baseline failures are reported rather than altered.

**Status:** Executing. Wave 1 is complete; Waves 2 and 3 remain. Existing implementation and tests still require phase-level verification.

## Deferred Beyond v1

Student-specific exam scores, achievements, fee details, medical records, uniform ordering, and student resource publication require verified backend contracts and authorization before they can be enabled. They are not a reason to invent backend changes within this milestone.

## Coverage

| Requirement | Phase |
|-------------|-------|
| NAV-01–NAV-06 | Phase 1 |
| DATA-01–DATA-07 | Phase 1 |
| SAFE-01–SAFE-02 | Phase 1 |
| UI-01–UI-02 | Phase 1 |
| TEST-01 | Phase 1 |

**Mapped:** 18/18 v1 requirements. **Unmapped:** 0.
