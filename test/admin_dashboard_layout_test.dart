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

      final messages = find.text('New Messages');
      final events = find.text('Upcoming Events');
      final news = find.text('News');
      final calendar = find.text('Calendar');
      expect(messages, findsOneWidget);
      expect(events, findsOneWidget);
      expect(news, findsOneWidget);
      expect(calendar, findsOneWidget);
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

      tester.view.physicalSize = const Size(1024, 768);
      await tester.pump();
      expect(find.byType(DashboardExtraQuickAccess), findsOneWidget);
      expect(find.text('New Messages'), findsNothing);
    },
  );
}
