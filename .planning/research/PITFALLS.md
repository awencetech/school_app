# Domain Pitfalls

**Domain:** Responsive authenticated Student Menu
**Researched:** 2026-12-14
**Scope:** 16 visible controls, their directly relevant destinations, and unsupported backend capabilities
**Overall confidence:** LOW (source-classification seam returned LOW for web-fetch evidence; findings are corroborated by official Flutter, OWASP, MDN, and Express documentation)

## Critical Pitfalls

### Pitfall 1: Treating authentication as authorization
**What goes wrong:** A valid login is assumed to make every student destination safe, so a student can request another student's record or use a teacher/admin-only action.
**Why it happens:** Role checks are placed only in Flutter navigation or inferred from a token payload.
**Consequences:** Cross-user data exposure, unauthorized writes, and a false sense of security.
**Prevention:** Enforce deny-by-default authorization on every backend endpoint; derive identity from trusted server authentication; enforce both role and object ownership, using ownership-scoped queries where possible. Keep the client guard for UX, never as the security boundary.
**Detection:** A student account can substitute another user's identifier and receive that user's data, or invoke a route intended for another role.
**Confidence:** HIGH (OWASP Authorization and IDOR guidance).

### Pitfall 2: Using client-supplied identifiers as the student identity
**What goes wrong:** The UI sends a student ID from route arguments, storage, or a request body and the backend trusts it.
**Why it happens:** It is convenient to pass IDs through navigation and appears to work in happy-path tests.
**Consequences:** Insecure direct object references (IDOR) expose or modify records belonging to another student.
**Prevention:** Resolve the student from the authenticated server-side principal and scope queries to that principal. Reject mismatched identifiers; test with two student accounts and all read/write operations.
**Detection:** Changing one route or request parameter reveals another student's profile, attendance, diary, leave, or PTM record.
**Confidence:** HIGH (OWASP IDOR Prevention Cheat Sheet).

### Pitfall 3: Fabricating or presenting unsupported backend capabilities as live
**What goes wrong:** Exam results, achievements, fees, medical information, or uniform ordering are shown with placeholder or invented records, or a tap silently succeeds without a supported endpoint.
**Why it happens:** The visible menu is treated as a requirement to make every item operational before backend support is verified.
**Consequences:** Misleading records, incorrect decisions, broken trust, and accidental scope expansion into invented APIs.
**Prevention:** Maintain an explicit capability matrix. Enable only verified authenticated endpoints; otherwise show a clear unavailable state and do not fabricate data or success outcomes. Do not add endpoints, fields, or actions merely to satisfy the UI.
**Detection:** Any displayed value lacks a real authorized source, or an action reports success without a confirmed backend operation.
**Confidence:** HIGH (project scope and data-integrity constraints; no external claim required).

### Pitfall 4: Hiding API failures behind a generic success or blank screen
**What goes wrong:** Network errors, 401/403 responses, 404s, 429s, 503s, and unexpected failures all become the same empty UI or a misleading success.
**Why it happens:** The client checks only for a 200 response or assumes the response shape is stable.
**Consequences:** Users retry incorrectly, sessions appear valid after expiration, and real outages or authorization failures are concealed.
**Prevention:** Map status classes deliberately: 401 clears/re-authenticates; 403 shows access denied; 404 distinguishes missing content; 429/503 offers retry respecting `Retry-After`; 500 shows a generic retryable failure while logging details server-side. Preserve a distinct loading, empty, error, and retry state.
**Detection:** A failed request leaves stale data, a perpetual spinner, a blank page, or a success snackbar.
**Confidence:** HIGH (MDN HTTP status docs and OWASP Error Handling guidance).

## Moderate Pitfalls

### Pitfall 5: Responsive layout based on device type or orientation
**What goes wrong:** Phone/tablet/desktop or portrait/landscape checks produce clipped grids, oversized controls, or a navigation pattern that does not fit the actual app window.
**Why it happens:** The implementation uses device labels or orientation as proxies for available space.
**Prevention:** Base layout on `LayoutBuilder` constraints or `MediaQuery.sizeOf`; use a bottom bar for narrow layouts and a rail for wide layouts without locking orientation. Test mobile, tablet, desktop, resizing, and large text.
**Detection:** Controls overflow or become unreachable when the app window is resized or split-screened.
**Confidence:** HIGH (Flutter adaptive-layout guidance).

### Pitfall 6: Making 16 controls visually present but inaccessible
**What goes wrong:** Cards and footer items have no meaningful semantics, insufficient target size or contrast, poor keyboard traversal, or no visible focus state.
**Why it happens:** Gesture-only custom widgets and icon-only controls are added without accessibility checks.
**Prevention:** Use standard Material controls where possible; give every custom control a clear label and action; maintain at least 48x48 dp Android / 44x44 pt iOS targets; verify contrast, large text, TalkBack/VoiceOver, keyboard traversal, and visible focus. Add Flutter accessibility guideline tests.
**Detection:** A screen reader announces only “button,” a control cannot be reached by Tab, or targets overlap at large text scale.
**Confidence:** HIGH (Flutter accessibility guidance).

### Pitfall 7: Footer navigation that loses route and state semantics
**What goes wrong:** The five footer actions navigate inconsistently, duplicate the current route, reset state, or leave the back stack and selected item out of sync.
**Why it happens:** Footer callbacks are implemented independently instead of sharing a destination model and route policy.
**Prevention:** Define one destination list with labels, icons, route targets, and selected state; ensure each action has one deterministic behavior, preserves or intentionally resets state, and remains compatible with the existing navigator. Test back behavior and direct route entry.
**Detection:** Repeated taps create duplicate pages, the selected footer item disagrees with the displayed page, or back returns to an unexpected screen.
**Confidence:** MEDIUM (Flutter navigation API guidance plus project-specific route behavior).

### Pitfall 8: Unhandled asynchronous backend errors
**What goes wrong:** Promise rejection or callback errors escape the route handler, produce an unhandled rejection, or return an inconsistent error payload.
**Why it happens:** Async handlers are not returned or errors from callback APIs are not passed to Express error middleware.
**Prevention:** Use async handlers and ensure rejections reach centralized error middleware; pass callback errors to `next`; return a generic client-safe response and log diagnostic details server-side. Test failure paths, not only happy paths.
**Detection:** Process crashes, logs contain unhandled rejection warnings, or the client receives stack traces or inconsistent JSON.
**Confidence:** HIGH (Express error-handling documentation and OWASP Error Handling guidance).

### Pitfall 9: Using 501 or 404 for an intentionally unavailable feature
**What goes wrong:** Unsupported functions are represented as generic missing routes or server failures, making them indistinguishable from bugs.
**Why it happens:** The UI or backend uses a catch-all 404/500 for every unimplemented action.
**Prevention:** Keep unsupported capabilities explicitly documented and disabled in the UI. If a backend capability is deliberately not implemented, use a deliberate, stable contract (for example a clear 501 or a documented feature-unavailable response) and avoid implying that a route typo or transient outage caused it. Do not invent a new endpoint merely to provide a placeholder.
**Detection:** Logs or UI cannot distinguish “not implemented” from “route missing,” “method forbidden,” or “service unavailable.”
**Confidence:** HIGH (MDN 501/404/405 definitions).

## Minor Pitfalls

### Pitfall 10: Rebuilding the entire menu for every state change
**What goes wrong:** Loading or selection changes cause excessive rebuilds and janky layout on lower-end devices.
**Why it happens:** A large menu widget mixes navigation, data loading, and presentation.
**Prevention:** Split the menu into small widgets, keep stable destination definitions, and use `const` widgets where possible.
**Detection:** Frame drops or broad widget rebuilds during selection/loading changes.
**Confidence:** MEDIUM (Flutter adaptive-design best practices).

### Pitfall 11: Losing menu state during resize or recreation
**What goes wrong:** Scroll position or selected destination resets when the window changes size or the route rebuilds.
**Why it happens:** State is stored only in ephemeral widget fields or the layout rebuild replaces the navigation subtree.
**Prevention:** Preserve selected state and scroll position through the existing state-management/route structure; test resize and orientation changes.
**Detection:** The menu jumps to the top or resets selection after resizing.
**Confidence:** MEDIUM (Flutter adaptive-design guidance).

## Phase-Specific Warnings

| Phase Topic | Likely Pitfall | Mitigation |
|-------------|----------------|------------|
| Backend capability inventory | Unsupported features presented as live | Build and approve an endpoint/role/data-source matrix before enabling controls |
| Authentication and role guards | Client-only authorization or IDOR | Enforce server-side role and ownership checks; test with two users and a non-student role |
| Menu destinations | Navigation or route-state drift | Centralize destination metadata and verify all 10 cards plus back behavior |
| Footer navigation | State/selection mismatch | Use one shared destination model and test all five actions and back-stack behavior |
| Responsive layout | Device/orientation-based branching | Use constraints and test narrow, medium, wide, resize, and large-text layouts |
| Accessibility | Gesture-only controls or weak semantics | Apply labels, target-size, contrast, focus, and screen-reader tests |
| Loading/error/empty states | Generic or misleading failure handling | Define status-specific behavior and test 401, 403, 404, 429, 503, 500, timeout, empty, and retry |
| Unsupported functions | Fabricated records or fake success | Render explicit unavailable states; never invent APIs or records |

## Sources

- [Flutter accessibility](https://docs.flutter.dev/ui/accessibility) — official; last updated 2026-07-31.
- [Flutter accessibility design and styling](https://docs.flutter.dev/ui/accessibility/ui-design-and-styling) — official; last updated 2026-11-23.
- [Flutter accessibility testing](https://docs.flutter.dev/ui/accessibility/accessibility-testing) — official; last updated 2026-10-23.
- [Flutter adaptive layout guidance](https://docs.flutter.dev/ui/adaptive-responsive/general) — official; last updated 2026-05-05.
- [Flutter adaptive design best practices](https://docs.flutter.dev/ui/adaptive-responsive/best-practices) — official; last updated 2026-11-23.
- [Flutter NavigationBar API](https://api.flutter.dev/flutter/material/NavigationBar-class.html) — official.
- [Flutter NavigationRail API](https://api.flutter.dev/flutter/material/NavigationRail-class.html) — official.
- [OWASP Authorization Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Authorization_Cheat_Sheet.html).
- [OWASP Insecure Direct Object Reference Prevention Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Insecure_Direct_Object_Reference_Prevention_Cheat_Sheet.html).
- [OWASP Error Handling Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Error_Handling_Cheat_Sheet.html).
- [Express Error Handling](https://expressjs.com/en/guide/error-handling/) — official.
- [MDN HTTP 401](https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Status/401), [403](https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Status/403), [404](https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Status/404), [429](https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Status/429), [500](https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Status/500), [501](https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Status/501), and [503](https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Status/503).
