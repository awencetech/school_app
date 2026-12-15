---
phase: "1"
slug: "complete-and-verify-the-student-menu"
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-12-14"
---

# Phase 1 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | Flutter `flutter_test` |
| **Config file** | `pubspec.yaml` |
| **Quick run command** | `flutter test test/student_menu_screen_navigation_test.dart test/student_fee_navigation_test.dart test/student_resources_navigation_test.dart test/logout_confirmation_dialog_test.dart test/auth_route_regression_test.dart` |
| **Full suite command** | `flutter test` |
| **Estimated runtime** | Focused ~12 seconds; full suite ~65 seconds |

## Sampling Rate

- **After each implementation task:** Run its focused Flutter test selector.
- **After each plan wave:** Run the focused suite above and `flutter analyze`.
- **Before phase verification:** Run `flutter test` and report all known unrelated failures; do not broaden scope to repair them.
- **Max feedback latency:** ~12 seconds for focused behavior tests.
- **Commit policy:** No commits or pushes; validation runs after each completed task instead.

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 01-01-01 | 01-01 | 1 | NAV-01–NAV-06, SAFE-01 | T-01-01, T-01-02 | Student-only route remains guarded; prior-route and standalone Back work; cancel does not log out | widget/integration | `flutter test test/student_menu_screen_navigation_test.dart test/logout_confirmation_dialog_test.dart test/auth_route_regression_test.dart` | Yes | pending |
| 01-01-02 | 01-01 | 1 | DATA-01, SAFE-01 | T-01-03 | Authenticated profile loading/error/null/populated states use server-derived identity | widget | `flutter test test/student_menu_screen_navigation_test.dart test/widget_test.dart --plain-name "StudentInfoScreen shows an unavailable state without an authenticated student"` | Yes | pending |
| 01-02-01 | 01-02 | 2 | DATA-02–DATA-06, SAFE-02 | T-01-04, T-01-05, T-01-06 | Supported data states preserve server scope/order and confirmed leave behavior | widget/service | `flutter test test/student_menu_screen_navigation_test.dart test/student_resources_navigation_test.dart test/widget_test.dart` | Yes | pending |
| 01-02-02 | 01-02 | 2 | DATA-02–DATA-06, TEST-01 | T-01-04, T-01-05, T-01-06 | Loading, empty, error, populated, and pending-submit states are asserted with fakes | widget/service | `flutter test test/student_menu_screen_navigation_test.dart test/student_resources_navigation_test.dart test/widget_test.dart` | Yes | pending |
| 01-03-01 | 01-03 | 3 | DATA-07, SAFE-02 | T-01-07, T-01-08 | Unsupported destinations expose only truthful unavailable states | widget | `flutter test test/student_fee_navigation_test.dart test/student_menu_screen_navigation_test.dart test/student_achievement_card_test.dart test/widget_test.dart` | Yes | pending |
| 01-03-02 | 01-03 | 3 | UI-01–UI-02, TEST-01 | T-01-09 | All controls remain accessible and responsive; focused/full regression evidence is recorded | widget/analyzer | `flutter test test/student_menu_screen_navigation_test.dart test/student_fee_navigation_test.dart test/student_resources_navigation_test.dart test/logout_confirmation_dialog_test.dart test/auth_route_regression_test.dart` | Yes | pending |

## Wave 0 Requirements

Existing Flutter test infrastructure, screen tests, route guards, services, and backend endpoints cover the planned validation. No new test framework, dependency, or Wave 0 setup is required.

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|-------------|------------------|
| Real records and leave request on a deployed backend | DATA-01–DATA-06 | Widget tests use test services and cannot establish live credentials, backend availability, or school data correctness. | Sign in with an authorized student account; inspect only that account's profile, attendance, diary, PTM status, and resources; submit a valid leave request only in a test-approved environment and verify the backend response. |
| Device safe area, accessibility, and large text | UI-01–UI-02 | Widget viewport checks cannot fully validate OS insets, TalkBack/VoiceOver, or physical-device contrast. | Check a phone with bottom insets plus tablet/desktop widths; test text scale 1.3 and 2.0, keyboard/screen-reader labels, selected footer state, and visible tap targets. |

## Validation Sign-Off

- [ ] Every generated task has a runnable focused `<automated>` verification with an explicit failure condition.
- [ ] Sampling continuity: no three consecutive tasks without automated verification.
- [ ] No Wave 0 dependencies remain.
- [ ] No watch-mode flags.
- [ ] Focused feedback latency remains below 15 seconds.
- [ ] `nyquist_compliant: true` set only after phase validation is complete.

**Approval:** pending
