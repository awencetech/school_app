import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:school_app/generated/l10n/app_localizations.dart';
import 'package:school_app/screens/admin/admin_dashboard.dart';
import 'package:school_app/services/app_state.dart';
import 'package:school_app/services/main_page_info_repository.dart';
import 'package:school_app/services/school_config_service.dart';
import 'package:school_app/services/user_menu_state.dart';
import 'package:school_app/widgets/adaptive_role_shell.dart';
import 'package:school_app/widgets/dashboard_extra_quick_access.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Admin footer opens its Quick Menu popup', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final appState = AppState();
    await appState.initialization;
    await appState.setAuthenticatedUser(
      userId: 'admin-quick-menu-test',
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

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AppState>.value(value: appState),
          ChangeNotifierProvider<SchoolConfigService>.value(
            value: schoolConfig,
          ),
          ChangeNotifierProvider<UserMenuState>(create: (_) => UserMenuState()),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AdminDashboard(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Logout'), findsNothing);
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('MMHSS')),
      findsOneWidget,
    );
    await tester.tap(find.text('Quick Menu'));
    await tester.pump(const Duration(milliseconds: 220));

    expect(
      find.byKey(const ValueKey('admin-quick-menu-popup')),
      findsOneWidget,
    );
    expect(find.text('Messages\nH/W/CW'), findsOneWidget);
    expect(find.text('Calendar\nEvents/Holidays'), findsOneWidget);
    expect(find.text('Dashboard\nSummary Info'), findsOneWidget);
    await tester.tap(find.text('Logout'));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Confirm Logout'), findsOneWidget);
    await tester.tap(find.text('No, Stay Logged In'));
    await tester.pump(const Duration(milliseconds: 250));
  });

  testWidgets(
    'dashboard uses split desktop layout and adapts on tablet',
    skip: !kIsWeb,
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1915, 931);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      final appState = AppState();
      await appState.initialization;
      await appState.setAuthenticatedUser(
        userId: 'admin-layout-test',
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

      Widget buildDashboard() {
        return MultiProvider(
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
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const RoleDesktopMode(
              enabled: true,
              desktop: true,
              child: AdminDashboard(),
            ),
          ),
        );
      }

      await tester.pumpWidget(buildDashboard());
      await tester.pump();
      expect(tester.takeException(), isNull);

      final messages = find.text('New Messages');
      final events = find.text('Upcoming Events');
      final news = find.text('News');
      final calendar = find.text('Calendar');
      expect(messages, findsOneWidget);
      expect(events, findsOneWidget);
      expect(news, findsOneWidget);
      expect(calendar, findsOneWidget);
      final shortcutIcon = find.byIcon(Icons.message_outlined).first;
      final shortcutIconBackground = find
          .ancestor(of: shortcutIcon, matching: find.byType(Container))
          .first;
      expect(tester.getSize(shortcutIconBackground), const Size(32, 32));
      final shortcutIconContainer = tester.widget<Container>(
        shortcutIconBackground,
      );
      final shortcutDecoration =
          shortcutIconContainer.decoration! as BoxDecoration;
      expect(shortcutDecoration.color, const Color(0xFFFF7043));
      expect(shortcutDecoration.borderRadius, BorderRadius.circular(8));
      final shortcutGlyph = tester.widget<Icon>(
        find.descendant(
          of: shortcutIconBackground,
          matching: find.byType(Icon),
        ),
      );
      expect(shortcutGlyph.size, 16);
      expect(shortcutGlyph.color, Colors.white);
      expect(find.text('Reports'), findsNothing);
      expect(find.text('Options'), findsNothing);
      expect(find.text('Institute'), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('admin-dashboard-header')),
          matching: find.text('MMHSS'),
        ),
        findsOneWidget,
      );
      expect(find.text('admin@example.test'), findsNothing);
      expect(find.text('Administrator'), findsNothing);
      expect(find.text('Quick Access'), findsOneWidget);
      expect(find.text('Quick Options'), findsNothing);
      expect(find.text('Admin Workspace'), findsNothing);
      expect(find.text('Daily Shortcuts'), findsNothing);
      expect(find.text('Know your School'), findsOneWidget);
      expect(find.text('Other Options'), findsOneWidget);
      expect(find.text('Other\nMenu'), findsWidgets);
      expect(find.text('Student Management'), findsOneWidget);
      expect(find.text('Staff Resources'), findsOneWidget);
      expect(find.text('Logout'), findsOneWidget);
      expect(find.text('Quick Menu'), findsOneWidget);
      expect(find.byIcon(Icons.more_vert), findsOneWidget);
      expect(
        find.byKey(const ValueKey('admin-dashboard-header')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('admin-dashboard-footer')),
        findsOneWidget,
      );
      expect(
        tester
            .getRect(find.byKey(const ValueKey('admin-dashboard-sidebar')))
            .width,
        closeTo(1915 * 0.32, 1),
      );
      expect(
        tester
            .getRect(find.byKey(const ValueKey('admin-dashboard-header')))
            .width,
        closeTo(1915, 1),
      );
      final sidebar = tester.getRect(
        find.byKey(const ValueKey('admin-dashboard-sidebar')),
      );
      expect(
        tester
            .getRect(find.byKey(const ValueKey('admin-dashboard-poster')))
            .left,
        closeTo(sidebar.left, 1),
      );
      expect(
        tester
            .getRect(find.byKey(const ValueKey('admin-dashboard-poster')))
            .right,
        closeTo(sidebar.right, 1),
      );
      expect(
        tester
            .getRect(
              find.byKey(const ValueKey('admin-dashboard-running-content')),
            )
            .left,
        closeTo(sidebar.left, 1),
      );
      expect(
        tester
            .getRect(
              find.byKey(const ValueKey('admin-dashboard-running-content')),
            )
            .right,
        closeTo(sidebar.right, 1),
      );
      expect(
        tester.getTopLeft(news).dx,
        greaterThan(tester.getTopLeft(messages).dx),
      );
      expect(
        tester.getTopLeft(events).dx,
        closeTo(tester.getTopLeft(messages).dx, 1),
      );
      expect(
        tester.getTopLeft(news).dy,
        closeTo(tester.getTopLeft(messages).dy, 1),
      );
      expect(
        tester.getTopLeft(events).dy,
        greaterThan(tester.getTopLeft(messages).dy),
      );

      await tester.tap(find.text('Quick Menu'));
      await tester.pump(const Duration(milliseconds: 220));
      expect(
        find.byKey(const ValueKey('admin-quick-menu-popup')),
        findsOneWidget,
      );
      expect(find.text('Messages\nH/W/CW'), findsOneWidget);
      expect(find.text('Calendar\nEvents/Holidays'), findsOneWidget);
      expect(find.text('Dashboard\nSummary Info'), findsOneWidget);
      await tester.tap(find.text('Quick Menu'));
      await tester.pump(const Duration(milliseconds: 220));

      await tester.tap(
        find.descendant(
          of: find.byKey(const ValueKey('admin-dashboard-header')),
          matching: find.text('Logout'),
        ),
      );
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump();
      expect(find.text('Confirm Logout'), findsOneWidget);
      await tester.tap(find.text('No, Stay Logged In'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump();

      tester.view.physicalSize = const Size(1024, 768);
      await tester.pump();
      expect(
        find.byKey(const ValueKey('admin-dashboard-sidebar')),
        findsNothing,
      );
      expect(find.byType(DashboardExtraQuickAccess), findsOneWidget);
      expect(find.text('New Messages'), findsNothing);
      expect(find.byIcon(Icons.menu), findsOneWidget);
      expect(find.byIcon(Icons.grid_view_outlined), findsNothing);
      for (final icon in [
        Icons.group,
        Icons.person,
        Icons.class_,
        Icons.group_work,
        Icons.edit,
        Icons.medical_services,
        Icons.location_on,
        Icons.badge,
        Icons.approval,
        Icons.people_alt,
      ]) {
        expect(find.byIcon(icon), findsWidgets);
      }
    },
  );
}
