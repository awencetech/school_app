import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:school_app/routes/app_route_access_guard.dart';
import 'package:school_app/routes/app_router.dart';
import 'package:school_app/routes/app_routes.dart';
import 'package:school_app/services/app_state.dart';
import 'package:school_app/widgets/logout_confirmation_dialog.dart';

void main() {
  testWidgets('No closes the dialog without invoking logout', (tester) async {
    var logoutCalls = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => LogoutConfirmationDialog.show(
              context,
              onConfirm: () async => logoutCalls++,
            ),
            child: const Text('Open logout'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open logout'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm Logout'), findsOneWidget);

    await tester.tap(find.text('No, Stay Logged In'));
    await tester.pumpAndSettle();

    expect(find.text('Confirm Logout'), findsNothing);
    expect(logoutCalls, 0);
  });

  testWidgets('supports an invocation-specific cancel label', (tester) async {
    var logoutCalls = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => LogoutConfirmationDialog.show(
              context,
              cancelLabel: 'Stay signed in',
              onConfirm: () async => logoutCalls++,
            ),
            child: const Text('Open logout'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open logout'));
    await tester.pumpAndSettle();
    expect(find.text('Stay signed in'), findsOneWidget);
    expect(find.text('No, Stay Logged In'), findsNothing);

    await tester.tap(find.text('Stay signed in'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm Logout'), findsNothing);
    expect(logoutCalls, 0);
  });

  testWidgets('Yes invokes logout once and prevents duplicate taps', (
    tester,
  ) async {
    var logoutCalls = 0;
    final logoutCompleter = Future<void>.delayed(
      const Duration(milliseconds: 100),
      () => logoutCalls++,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => LogoutConfirmationDialog.show(
              context,
              onConfirm: () => logoutCompleter,
            ),
            child: const Text('Open logout'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open logout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes, Logout'));
    await tester.tap(find.text('Yes, Logout'), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pumpAndSettle();

    expect(logoutCalls, 1);
    expect(find.text('Confirm Logout'), findsNothing);
  });

  testWidgets(
    'logout error keeps the dialog open and re-enables confirmation',
    (tester) async {
      var attempts = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => LogoutConfirmationDialog.show(
                  context,
                  onConfirm: () async {
                    attempts++;
                    throw StateError('synthetic logout failure');
                  },
                ),
                child: const Text('Open logout'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open logout'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yes, Logout'));
      await tester.pumpAndSettle();

      expect(attempts, 1);
      expect(find.text('Confirm Logout'), findsOneWidget);
      expect(find.text('Unable to log out. Please try again.'), findsOneWidget);
      expect(find.text('Yes, Logout'), findsOneWidget);
    },
  );

  testWidgets('confirmed logout opens the Login tab', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final appState = AppState();
    await appState.initialization;
    await appState.setAuthenticatedUser(
      userId: 'fixture-user',
      email: 'fixture@example.test',
      role: 'admin',
    );
    addTearDown(appState.dispose);

    Widget buildPage() => Scaffold(
      body: Consumer<AppState>(
        builder: (context, state, _) => Column(
          children: [
            Text('Current route: ${ModalRoute.of(context)?.settings.name}'),
            if (state.isLoggedIn)
              Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => confirmAndLogout(context),
                  child: const Text('Logout'),
                ),
              )
            else
              Text(state.bottomNavIndex == 4 ? 'Login' : 'Home'),
          ],
        ),
      ),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: appState,
        child: MaterialApp(
          initialRoute: AppRoutes.adminDashboard,
          onGenerateInitialRoutes: (_) => [
            MaterialPageRoute<void>(
              settings: const RouteSettings(name: AppRoutes.adminDashboard),
              builder: (_) => buildPage(),
            ),
          ],
          onGenerateRoute: (settings) => MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => buildPage(),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm Logout'), findsOneWidget);
    await tester.tap(find.text('Yes, Logout'));
    await tester.pumpAndSettle();

    expect(appState.isLoggedIn, isFalse);
    expect(appState.currentAuthToken, isNull);
    expect(appState.currentUserId, isNull);
    expect(appState.bottomNavIndex, 4);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Current route: ${AppRoutes.main}'), findsOneWidget);
    expect(Navigator.of(tester.element(find.text('Login'))).canPop(), isFalse);
  });

  testWidgets(
    'confirmed logout with a route guard clears history and denies Admin back navigation',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final appState = AppState();
      await appState.initialization;
      await appState.setAuthenticatedUser(
        userId: 'guarded-fixture-user',
        email: 'admin@example.test',
        role: 'admin',
      );
      addTearDown(appState.dispose);

      final navigatorKey = GlobalKey<NavigatorState>();
      final observer = _MainRoutePushObserver();

      Widget buildRoute(RouteSettings settings) {
        return Scaffold(
          body: AppRouteAccessGuard(
            allowedRoles: AppRouter.allowedRolesForRoute(settings.name),
            child: Builder(
              builder: (context) {
                if (settings.name == AppRoutes.adminDashboard &&
                    appState.isLoggedIn) {
                  return ElevatedButton(
                    onPressed: () {
                      confirmAndLogout(context);
                      confirmAndLogout(context);
                    },
                    child: const Text('Logout'),
                  );
                }
                return Text(settings.name == AppRoutes.main ? 'Main' : 'Admin');
              },
            ),
          ),
        );
      }

      await tester.pumpWidget(
        ChangeNotifierProvider<AppState>.value(
          value: appState,
          child: MaterialApp(
            navigatorKey: navigatorKey,
            navigatorObservers: [observer],
            initialRoute: AppRoutes.adminDashboard,
            onGenerateInitialRoutes: (_) => [
              MaterialPageRoute<void>(
                settings: const RouteSettings(name: AppRoutes.adminDashboard),
                builder: (_) => buildRoute(
                  const RouteSettings(name: AppRoutes.adminDashboard),
                ),
              ),
            ],
            onGenerateRoute: (settings) => MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => buildRoute(settings),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();
      expect(find.text('Confirm Logout'), findsOneWidget);
      await tester.tap(find.text('Yes, Logout'));
      await tester.pumpAndSettle();

      expect(appState.isLoggedIn, isFalse);
      expect(appState.currentUserId, isNull);
      expect(appState.isLogoutNavigationPending, isFalse);
      expect(find.text('Main'), findsOneWidget);
      expect(observer.mainPushes, 1, reason: observer.pushedRoutes.toString());
      expect(navigatorKey.currentState!.canPop(), isFalse);

      navigatorKey.currentState!.pushNamed<void>(AppRoutes.adminDashboard);
      await tester.pumpAndSettle();

      expect(find.text('Admin'), findsNothing);
      expect(find.text('Main'), findsOneWidget);
      expect(navigatorKey.currentState!.canPop(), isFalse);
    },
  );
}

class _MainRoutePushObserver extends NavigatorObserver {
  int mainPushes = 0;
  final List<String?> pushedRoutes = [];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushedRoutes.add(route.settings.name);
    if (route.settings.name == AppRoutes.main) mainPushes++;
    super.didPush(route, previousRoute);
  }
}
