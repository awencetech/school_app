import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:school_app/generated/l10n/app_localizations.dart';
import 'package:school_app/routes/app_routes.dart';
import 'package:school_app/services/app_state.dart';
import 'package:school_app/services/app_route_observer.dart';
import 'package:school_app/services/main_page_info_repository.dart';
import 'package:school_app/services/school_config_service.dart';
import 'package:school_app/screens/achievements/achievements_screen.dart';
import 'package:school_app/screens/home/home_screen.dart';
import 'package:school_app/screens/home/main_shell.dart';
import 'package:school_app/screens/login/login_screen.dart';
import 'package:school_app/screens/school/school_screen.dart';
import 'package:school_app/screens/support/support_screen.dart';
import 'package:school_app/widgets/appbar/custom_app_bar.dart';
import 'package:school_app/widgets/navigation/app_bottom_navigation.dart';

Future<AppState> _createStudentState() async {
  SharedPreferences.setMockInitialValues({});
  final state = AppState();
  await state.initialization;
  await state.setAuthenticatedUser(
    userId: 'student-100',
    email: 'student@example.test',
    role: 'student',
    token: 'test-token',
  );
  return state;
}

Future<AppState> _createGuestState() async {
  SharedPreferences.setMockInitialValues({});
  final state = AppState();
  await state.initialization;
  return state;
}

Widget _navigationHarness(AppState state) =>
    ChangeNotifierProvider<AppState>.value(
      value: state,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        onGenerateInitialRoutes: (_) => [
          MaterialPageRoute<void>(
            settings: const RouteSettings(name: AppRoutes.studentDashboardInfo),
            builder: (_) => const _StudentDestinationPage(),
          ),
        ],
        onGenerateRoute: (settings) {
          if (settings.name == AppRoutes.main) {
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => const _MainDestinationPage(),
            );
          }
          if (settings.name == AppRoutes.studentDashboardInfo) {
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => const _StudentDestinationPage(),
            );
          }
          return null;
        },
      ),
    );

class _StudentDestinationPage extends StatelessWidget {
  const _StudentDestinationPage();

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(child: Text('Student destination')),
    bottomNavigationBar: AppBottomNavigation(),
  );
}

class _MainDestinationPage extends StatelessWidget {
  const _MainDestinationPage();

  @override
  Widget build(BuildContext context) => Consumer<AppState>(
    builder: (context, state, _) => Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Main destination ${state.bottomNavIndex}'),
            TextButton(
              onPressed: () => Navigator.of(
                context,
              ).pushNamed(AppRoutes.studentDashboardInfo),
              child: const Text('Return to student destination'),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(lastItemOpensLogin: true),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('student page footer opens the selected main destination', (
    tester,
  ) async {
    final state = await _createStudentState();
    addTearDown(state.dispose);
    await tester.pumpWidget(_navigationHarness(state));
    await tester.pumpAndSettle();

    const destinations = <(String, int)>[
      ('Home', 0),
      ('School', 1),
      ('Explore', 2),
      ('Support', 3),
    ];

    for (final (label, index) in destinations) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(
        find.text('Main destination $index'),
        findsOneWidget,
        reason: label,
      );

      if (index != destinations.last.$2) {
        await tester.tap(find.text('Return to student destination'));
        await tester.pumpAndSettle();
      }
    }
  });

  testWidgets('Login opens the main Login tab from another route', (
    tester,
  ) async {
    final state = await _createGuestState();
    addTearDown(state.dispose);
    await tester.pumpWidget(_navigationHarness(state));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Main destination 4'), findsOneWidget);
  });

  testWidgets(
    'MainShell keeps Login in the desktop left panel with an empty right side',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1280, 800);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      final state = await _createGuestState();
      addTearDown(state.dispose);
      final schoolConfig = SchoolConfigService(
        repository: MainPageInfoRepository(
          baseUrl: 'https://example.test',
          client: MockClient((_) async => http.Response('{}', 404)),
        ),
      );
      addTearDown(schoolConfig.dispose);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AppState>.value(value: state),
            ChangeNotifierProvider<SchoolConfigService>.value(
              value: schoolConfig,
            ),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            onGenerateInitialRoutes: (_) => [
              MaterialPageRoute<void>(
                settings: const RouteSettings(name: AppRoutes.main),
                builder: (_) => const MainShell(),
              ),
            ],
            onGenerateRoute: (settings) => settings.name == AppRoutes.main
                ? MaterialPageRoute<void>(
                    settings: settings,
                    builder: (_) => const MainShell(),
                  )
                : null,
          ),
        ),
      );
      await tester.pump();

      final expectedPanelWidth = kIsWeb ? 1280 * 0.32 : 1280.0;
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(
        tester.getSize(find.byType(IndexedStack)).width,
        closeTo(expectedPanelWidth, 1),
      );
      expect(
        find.descendant(
          of: find.byType(BottomNavigationBar),
          matching: find.byIcon(Icons.explore),
        ),
        findsOneWidget,
      );

      const destinations = <(String, Type)>[
        ('School', SchoolScreen),
        ('Explore', AchievementsScreen),
        ('Support', SupportScreen),
        ('Login', LoginScreen),
        ('Home', HomeScreen),
      ];
      for (final (label, screenType) in destinations) {
        await tester.tap(
          find.descendant(
            of: find.byType(BottomNavigationBar),
            matching: find.text(label),
          ),
        );
        await tester.pump();
        expect(find.byType(screenType), findsOneWidget, reason: label);
        expect(
          tester.getSize(find.byType(IndexedStack)).width,
          closeTo(expectedPanelWidth, 1),
          reason: label,
        );
        if (label == 'Login' && kIsWeb) {
          expect(
            find.byKey(const ValueKey('desktop-login-empty-panel')),
            findsOneWidget,
          );
          expect(find.text('Coming Soon'), findsNothing);
        }
      }

      tester.view.physicalSize = const Size(390, 844);
      await tester.pump();
      expect(tester.getSize(find.byType(IndexedStack)).width, closeTo(390, 1));
      expect(
        tester.getSize(find.byType(BottomNavigationBar)).width,
        closeTo(390, 1),
      );
    },
  );

  testWidgets('repeated language taps push one route and Back returns once', (
    tester,
  ) async {
    var languageRouteCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [appRouteObserver],
        home: Scaffold(
          appBar: const CustomAppBar(),
          body: const Center(child: Text('Previous page')),
        ),
        routes: {
          AppRoutes.language: (_) {
            languageRouteCount++;
            return const Scaffold(
              body: Center(child: Text('Language selection')),
            );
          },
        },
      ),
    );
    await tester.pumpAndSettle();

    final languageButton = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.language),
    );
    languageButton.onPressed!();
    languageButton.onPressed!();
    await tester.pumpAndSettle();

    expect(languageRouteCount, 1);
    expect(find.text('Language selection'), findsOneWidget);
    Navigator.of(tester.element(find.text('Language selection'))).pop();
    await tester.pumpAndSettle();
    expect(find.text('Previous page'), findsOneWidget);
  });
}
