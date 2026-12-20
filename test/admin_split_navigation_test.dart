import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:school_app/generated/l10n/app_localizations.dart';
import 'package:school_app/routes/app_route_access_guard.dart';
import 'package:school_app/routes/app_router.dart';
import 'package:school_app/routes/app_routes.dart';
import 'package:school_app/screens/admin/admin_dashboard.dart';
import 'package:school_app/screens/admin/admin_other_options.dart';
import 'package:school_app/screens/admin/staff_management_page.dart';
import 'package:school_app/screens/admin/student_management_page.dart';
import 'package:school_app/screens/home/main_shell.dart';
import 'package:school_app/services/app_route_observer.dart';
import 'package:school_app/services/app_state.dart';
import 'package:school_app/services/main_page_info_repository.dart';
import 'package:school_app/services/school_config_service.dart';
import 'package:school_app/services/user_menu_state.dart';
import 'package:school_app/widgets/adaptive_role_shell.dart';
import 'package:school_app/widgets/admin_bottom_nav.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Admin sidebar targets resolve to their existing pages', (
    tester,
  ) async {
    AppRouter.markSplashShown();
    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    final context = tester.element(find.byType(SizedBox));
    const destinations = {
      AppRoutes.adminDashboard,
      AppRoutes.adminStudentOptions,
      AppRoutes.adminStaffOptions,
      AppRoutes.adminOtherGroups,
      AppRoutes.adminEmployeeAttendance,
      AppRoutes.adminKnowYourSchool,
      AppRoutes.adminQuickDashboardSummary,
      AppRoutes.adminMainEdit,
      AppRoutes.adminQuickMessages,
      AppRoutes.adminOtherOptions,
      AppRoutes.adminUserProfile,
      AppRoutes.supportQuery,
    };

    for (final destination in destinations) {
      final route =
          AppRouter.onGenerateRoute(RouteSettings(name: destination))
              as PageRouteBuilder<dynamic>;
      final page =
          route.pageBuilder(
                context,
                const AlwaysStoppedAnimation<double>(1),
                const AlwaysStoppedAnimation<double>(0),
              )
              as AppRouteAccessGuard;

      expect(
        page.child,
        isNot(isA<MainShell>()),
        reason: '$destination must not fall through to the blank/main route',
      );
      if (destination == AppRoutes.adminDashboard) {
        expect(page.child, isA<AdminDashboard>());
      } else if (destination == AppRoutes.adminStudentOptions) {
        expect(page.child, isA<StudentManagementPage>());
      } else if (destination == AppRoutes.adminStaffOptions) {
        expect(page.child, isA<StaffManagementPage>());
      }
    }
  });

  testWidgets(
    'admin dashboard shortcuts render actual pages beside the left panel',
    skip: !kIsWeb,
    (tester) async {
      AppRouter.markSplashShown();
      SharedPreferences.setMockInitialValues({});
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1280, 800);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      final appState = AppState();
      await appState.initialization;
      await appState.setAuthenticatedUser(
        userId: 'admin-shortcut-test',
        email: 'admin@example.test',
        role: 'admin',
      );
      addTearDown(appState.dispose);

      final schoolConfig = SchoolConfigService(
        repository: MainPageInfoRepository(
          baseUrl: 'https://example.test',
          client: MockClient((_) async => http.Response('{}', 404)),
        ),
      );
      addTearDown(schoolConfig.dispose);

      final navigatorKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AppState>.value(value: appState),
            ChangeNotifierProvider<SchoolConfigService>.value(
              value: schoolConfig,
            ),
            ChangeNotifierProvider<UserMenuState>(
              create: (_) => UserMenuState(),
            ),
          ],
          child: MaterialApp(
            navigatorKey: navigatorKey,
            initialRoute: AppRoutes.adminDashboard,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            navigatorObservers: [appRouteObserver],
            builder: (context, navigator) => AdaptiveRoleShell(
              navigatorKey: navigatorKey,
              child: navigator!,
            ),
            onGenerateRoute: AppRouter.onGenerateRoute,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final sidebar = find.byKey(const ValueKey('admin-dashboard-sidebar'));
      expect(sidebar, findsOneWidget);
      final otherOptionsShortcut = find.descendant(
        of: sidebar,
        matching: find.text('Other\nMenu'),
      );
      await tester.ensureVisible(otherOptionsShortcut);
      await tester.tap(otherOptionsShortcut);
      await tester.pumpAndSettle();

      expect(find.byType(AdminOtherOptions), findsOneWidget);
      expect(sidebar, findsOneWidget);
      expect(
        find.byKey(const ValueKey('admin-dashboard-content')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('admin-desktop-shell')), findsNothing);
      expect(find.byKey(const ValueKey('admin-desktop-footer')), findsNothing);
      expect(find.byType(AdminBottomNavigationBar), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byKey(const ValueKey('admin-dashboard-footer')),
          matching: find.text('Home'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AdminOtherOptions), findsNothing);
      expect(find.text('New Messages'), findsOneWidget);
      expect(sidebar, findsOneWidget);
    },
  );

  testWidgets(
    'Admin sidebar keeps its panel, routes pages, and tracks active sections',
    skip: !kIsWeb,
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1280, 800);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      final appState = AppState();
      await appState.initialization;
      await appState.setAuthenticatedUser(
        userId: 'admin-test-user',
        email: 'admin@example.test',
        role: 'admin',
      );
      addTearDown(appState.dispose);

      final schoolConfig = SchoolConfigService(
        repository: MainPageInfoRepository(
          baseUrl: 'https://example.test',
          client: MockClient((_) async => http.Response('{}', 404)),
        ),
      );
      addTearDown(schoolConfig.dispose);

      final navigatorKey = GlobalKey<NavigatorState>();
      const destinations = {
        'Dashboard': AppRoutes.adminDashboard,
        'Students': AppRoutes.adminStudentOptions,
        'Staff': AppRoutes.adminStaffOptions,
        'Classes & groups': AppRoutes.adminOtherGroups,
        'Attendance & leave': AppRoutes.adminEmployeeAttendance,
        'School information': AppRoutes.adminKnowYourSchool,
        'Reports': AppRoutes.adminQuickDashboardSummary,
        'School settings': AppRoutes.adminMainEdit,
        'Messages': AppRoutes.adminQuickMessages,
        'Groups/Class Bus': AppRoutes.adminQuickGroupsClassBus,
        'Check Approve': AppRoutes.adminQuickCheckApproval,
        'Track UNI Route 42': AppRoutes.adminQuickTrackUniRoute,
        'Track 57': AppRoutes.adminQuickTrackSp,
        'Track': AppRoutes.adminQuickTrack,
        'Other options': AppRoutes.adminOtherOptions,
        'Profile': AppRoutes.adminUserProfile,
        'Support': AppRoutes.supportQuery,
      };

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AppState>.value(value: appState),
            ChangeNotifierProvider<SchoolConfigService>.value(
              value: schoolConfig,
            ),
            ChangeNotifierProvider<UserMenuState>(
              create: (_) => UserMenuState(),
            ),
          ],
          child: MaterialApp(
            navigatorKey: navigatorKey,
            initialRoute: AppRoutes.adminDashboard,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            navigatorObservers: [appRouteObserver],
            builder: (context, navigator) => AdaptiveRoleShell(
              navigatorKey: navigatorKey,
              child: navigator!,
            ),
            onGenerateRoute: (settings) => PageRouteBuilder<void>(
              settings: settings,
              pageBuilder: (context, animation, secondaryAnimation) =>
                  AppRouteAccessGuard(
                    allowedRoles: AppRouter.allowedRolesForRoute(settings.name),
                    child: Scaffold(
                      body: Center(child: Text('Right page: ${settings.name}')),
                    ),
                  ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final desktopHeader = find.byKey(const ValueKey('admin-desktop-header'));
      final desktopFooter = find.byKey(const ValueKey('admin-desktop-footer'));
      expect(desktopHeader, findsOneWidget);
      expect(desktopFooter, findsOneWidget);
      expect(tester.getSize(desktopFooter).width, closeTo(1280, 1));
      expect(tester.getSize(desktopFooter).height, 66);
      expect(
        find.descendant(of: desktopFooter, matching: find.text('Logout')),
        findsOneWidget,
      );
      expect(
        tester
            .getSize(find.byKey(const ValueKey('admin-school-banner')))
            .height,
        280,
      );
      expect(
        find.descendant(of: desktopHeader, matching: find.text('MMHSS')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: desktopHeader,
          matching: find.text('admin@example.test'),
        ),
        findsOneWidget,
      );

      for (final destination in destinations.entries) {
        final item = find.text(destination.key).first;
        await tester.ensureVisible(item);
        await tester.tap(item);
        await tester.pumpAndSettle();

        expect(
          find.text('Right page: ${destination.value}'),
          findsOneWidget,
          reason: '${destination.key} should open its mapped page on the right',
        );
        expect(find.text('ADMIN WORKSPACE'), findsOneWidget);
        expect(desktopHeader, findsOneWidget);
        expect(desktopFooter, findsOneWidget);
        expect(
          find.descendant(
            of: desktopHeader,
            matching: find.byIcon(Icons.mail_outline),
          ),
          findsNothing,
        );
        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is Semantics &&
                widget.properties.label == destination.key &&
                widget.properties.selected == true,
          ),
          findsAtLeastNWidgets(1),
          reason: '${destination.key} should be highlighted as active',
        );
      }

      navigatorKey.currentState!.pushNamed<void>(
        '${AppRoutes.adminStaffOptions}/details',
      );
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.label == 'Staff' &&
              widget.properties.selected == true,
        ),
        findsOneWidget,
      );
      navigatorKey.currentState!.pop();
      await tester.pumpAndSettle();
      expect(
        find.text('Right page: ${AppRoutes.supportQuery}'),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.label == 'Support' &&
              widget.properties.selected == true,
        ),
        findsOneWidget,
      );
    },
  );
}
