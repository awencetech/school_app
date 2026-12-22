import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:school_app/generated/l10n/app_localizations.dart';
import 'package:school_app/screens/admin/admin_dashboard.dart';
import 'package:school_app/screens/staff/staff_dashboard.dart';
import 'package:school_app/screens/student/student_dashboard.dart';
import 'package:school_app/services/app_state.dart';
import 'package:school_app/services/main_page_info_repository.dart';
import 'package:school_app/services/school_config_service.dart';
import 'package:school_app/services/user_menu_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('successful School Name save updates all role headers', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await http.runWithClient(() async {
      final appState = AppState();
      await appState.initialization;
      addTearDown(appState.dispose);

      final schoolConfig = SchoolConfigService(
        repository: MainPageInfoRepository(
          baseUrl: 'https://school-name.test',
          client: MockClient((_) async => http.Response('{}', 200)),
        ),
      );
      addTearDown(schoolConfig.dispose);

      final dashboards = <({String role, Widget page})>[
        (role: 'admin', page: const AdminDashboard()),
        (role: 'staff', page: const StaffDashboard()),
        (role: 'student', page: const StudentDashboard()),
      ];

      for (final dashboard in dashboards) {
        await appState.setAuthenticatedUser(
          userId: '${dashboard.role}-school-name-test',
          email: '${dashboard.role}@example.test',
          role: dashboard.role,
          token: 'school-name-test-token',
        );
        schoolConfig.schoolName = 'Initial School';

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
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: dashboard.page,
            ),
          ),
        );
        await tester.pump();

        expect(
          find.descendant(
            of: find.byType(AppBar).first,
            matching: find.text('Initial School'),
          ),
          findsOneWidget,
          reason: '${dashboard.role} dashboard shows the configured name',
        );

        expect(await schoolConfig.save(schoolName: 'Updated School'), isTrue);
        await tester.pump();

        expect(
          find.descendant(
            of: find.byType(AppBar).first,
            matching: find.text('Updated School'),
          ),
          findsOneWidget,
          reason:
              '${dashboard.role} dashboard rebuilds after a successful save',
        );
      }

      final reopenedConfig = SchoolConfigService(
        repository: MainPageInfoRepository(
          baseUrl: 'https://school-name.test',
          client: MockClient((_) async => http.Response('{}', 200)),
        ),
      );
      addTearDown(reopenedConfig.dispose);
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AppState>.value(value: appState),
            ChangeNotifierProvider<SchoolConfigService>.value(
              value: reopenedConfig,
            ),
            ChangeNotifierProvider<UserMenuState>(
              create: (_) => UserMenuState(),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: StudentDashboard(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(reopenedConfig.schoolName, 'Updated School');
      expect(
        find.descendant(
          of: find.byType(AppBar).first,
          matching: find.text('Updated School'),
        ),
        findsOneWidget,
      );
    }, () => MockClient((_) async => http.Response('{}', 404)));
  });
}
