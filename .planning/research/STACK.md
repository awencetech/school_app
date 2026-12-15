# Technology Stack

**Project:** Student Menu improvement
**Researched:** 2026-12-14

## Recommended Stack

### Core Framework

| Technology | Version / constraint | Purpose | Why |
|------------|----------------------|---------|-----|
| Flutter | Existing project SDK; local installation reports 3.47.4 | Responsive Material UI and navigation | Use the existing Flutter app and SDK rather than introducing a second framework or changing app-wide design libraries. |
| Dart | Existing constraint `^3.12.2`; local installation reports 3.13.3 | Application and test code | The installed toolchain satisfies the project constraint; avoid a language/runtime upgrade for this screen. |
| `flutter_test` | SDK dependency | Widget, interaction, responsive, and accessibility tests | It provides `testWidgets`, `WidgetTester`, finders, matchers, viewport overrides, semantics, and accessibility guidelines. |
| `provider` | Existing dependency (`^6.1.5`) | Reuse the app's established state plumbing | The project already uses Provider; keep screen state at the narrowest existing provider or widget boundary rather than introducing another state-management package. |
| `http` | Existing dependency (`^1.2.2`) | Consume the existing authenticated API service | Inject an `http.Client` at the service boundary for testability; do not add endpoint or credential logic to the screen. |

### Supporting Patterns

| Pattern | Purpose | When to Use |
|---------|---------|-------------|
| `LayoutBuilder` + `MediaQuery.sizeOf` | Select layout from actual available width | Use `LayoutBuilder` for the menu content's constraints and `MediaQuery.sizeOf` only when the whole app window determines the branch. |
| `NavigationBar` / `NavigationRail` | Adaptive footer/navigation presentation | Use bottom navigation below 600 logical pixels and a navigation rail at 600 logical pixels or wider, following Material's window-size guidance. |
| `SafeArea` | Avoid notches and system UI intrusion | Wrap the scrollable body, not the whole `Scaffold`; do not nest redundant safe areas. |
| Existing `Navigator` routes | Preserve established route behavior | Keep current route names and `MaterialPageRoute` behavior; do not migrate routing architecture for this screen. |
| `PopScope` | Guard a back-navigation attempt | Use `onPopInvokedWithResult` only where confirmation or cleanup is genuinely required; do not use deprecated `WillPopScope`. |
| Existing `AppLocalizations` and `ThemeData` | Localized labels and established branding | Read labels through the existing generated localization API and colors/text styles from the existing theme. |
| `ThemeExtension` | Screen-specific semantic design tokens | Add only if the existing theme cannot express a genuinely reusable custom value; do not create a parallel theme system. |
| `MockClient` or a hand-written `http.Client` fake | Isolate API behavior in tests | Test 2xx, 401/403, 404/5xx, malformed JSON, and retry behavior without live network calls. |

## Recommended Implementation

1. **Keep the screen a presentation adapter over existing authenticated services.**
   - The screen receives already-authorized data/service abstractions through the existing dependency path.
   - It maps loading, success, empty, error, retry, and unavailable-capability states to widgets.
   - It does not read tokens, construct auth headers, infer endpoints, or fabricate records.

2. **Use width-based adaptive layout, not device-type or orientation branches.**
   - Define a small, named breakpoint (600 logical pixels is the Material baseline).
   - Build the menu cards in one shared content widget and vary only the surrounding navigation/layout.
   - Keep the menu scrollable; use a bounded-width content region on wide screens instead of stretching cards across the entire window.
   - Preserve state and scroll position when the window resizes; do not lock orientation.

3. **Preserve the app's navigation and localization contracts.**
   - Reuse existing route names and route arguments; use `Navigator`/`MaterialPageRoute` where the app already does so.
   - Keep authorization checks at the existing route/auth boundary.
   - Use localized strings for every visible label and semantic label; do not interpolate raw API fields into UI labels.
   - Consume `ThemeData.colorScheme`, `textTheme`, and existing component themes rather than hard-coded screen colors.

4. **Build explicit state UI.**
   - Loading: accessible progress indicator with a localized label.
   - Success: actual authorized records only.
   - Empty: localized empty state, not a fabricated example.
   - Error: localized explanation plus retry.
   - Unsupported capability: explicit unavailable state until the existing backend proves support.
   - 401/403: route through the application's existing auth/role handling; do not show protected data.

5. **Test behavior at the screen boundary.**
   - Inject fake services or a fake `http.Client`; never make live API calls from widget tests.
   - Use stable `Key`s for the back action, ten menu entries, five footer actions, retry, and logout confirmation.
   - Test narrow and wide viewports by setting `tester.view.physicalSize` and `devicePixelRatio`, then resetting them in teardown.
   - Verify taps, route callbacks/results, loading/error/empty/retry states, and that unsupported actions do not navigate.
   - Use `testWidgets`' default semantics, plus `meetsGuideline` checks for Android/iOS tap targets, text contrast, and labeled tap targets.
   - Test large text and narrow-width overflow manually and with widget tests; verify TalkBack/VoiceOver behavior on a device.

## Alternatives Considered

| Category | Recommended | Alternative | Why Not |
|----------|-------------|-------------|---------|
| State management | Existing Provider/widget state | Add Riverpod/Bloc/GetX | Adds a dependency and architecture migration outside this focused screen. |
| Responsive sizing | Width constraints and breakpoints | Device-type checks or orientation checks | Flutter docs explicitly recommend available-window constraints, because app windows may be resized or multi-windowed. |
| Navigation | Existing Navigator/routes | Replace with a new routing package | The request is a screen improvement, and the official guidance recommends a router only when deep-linking or complex route coordination requires it. |
| API testing | Injected `http.Client`/`MockClient` | Live backend calls in tests | Live calls are slow, flaky, and can expose authenticated data or environment-dependent behavior. |
| Theming | Existing `ThemeData`/localization | New screen-local theme package or parallel theme | It would fragment branding and add scope without a demonstrated need. |
| Design-library migration | Preserve current imports for this change | Migrate to standalone `material_ui`/`cupertino_ui` | Flutter 3.50 has introduced a standalone design-library transition, but migrating the app is a separate cross-project change and is explicitly outside this screen's scope. |

## Installation

No new packages are recommended. Keep the existing SDK dependencies and test dependencies:

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter
  http: ^1.2.2
  provider: ^6.1.5

dev_dependencies:
  flutter_test:
    sdk: flutter
```

If a test needs an HTTP fake, prefer `package:http/testing.dart` (`MockClient`) without adding a new package; the existing `http` dependency already provides it.

## Sources

- [Flutter adaptive and responsive design](https://docs.flutter.dev/ui/adaptive-responsive)
- [General approach to adaptive apps](https://docs.flutter.dev/ui/adaptive-responsive/general)
- [SafeArea and MediaQuery](https://docs.flutter.dev/ui/adaptive-responsive/safearea-mediaquery)
- [Adaptive design best practices](https://docs.flutter.dev/ui/adaptive-responsive/best-practices)
- [Navigation and routing](https://docs.flutter.dev/ui/navigation)
- [PopScope API](https://api.flutter.dev/flutter/widgets/PopScope-class.html)
- [Internationalizing Flutter apps](https://docs.flutter.dev/ui/internationalization)
- [ThemeData API](https://api.flutter.dev/flutter/material/ThemeData-class.html)
- [ThemeExtension API](https://api.flutter.dev/flutter/material/ThemeExtension-class.html)
- [Flutter accessibility](https://docs.flutter.dev/ui/accessibility)
- [Accessibility UI design and styling](https://docs.flutter.dev/ui/accessibility/ui-design-and-styling)
- [Accessibility testing](https://docs.flutter.dev/ui/accessibility/accessibility-testing)
- [Testing Flutter apps](https://docs.flutter.dev/testing/overview)
- [Widget testing introduction](https://docs.flutter.dev/cookbook/testing/widget/introduction)
- [Test orientation and viewport changes](https://docs.flutter.dev/cookbook/testing/widget/orientation)
- [Widget testing API: `WidgetTester`](https://api.flutter.dev/flutter/flutter_test/WidgetTester-class.html)
- [Widget testing API: `TestFlutterView`](https://api.flutter.dev/flutter/flutter_test/TestFlutterView-class.html)
- [HTTP package](https://pub.dev/packages/http)
- [Provider package](https://pub.dev/packages/provider)
- [Flutter 3.50 design-library migration notes](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui)

**Confidence:** MEDIUM. Official Flutter/Dart sources were checked directly, but the fetch seam classified `webfetch` as LOW confidence and the project-specific API contracts were intentionally not inspected. The recommendations therefore remain implementation-safe and do not claim unsupported backend behavior.
