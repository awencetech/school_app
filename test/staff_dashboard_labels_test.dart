import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:school_app/generated/l10n/app_localizations.dart';
import 'package:school_app/screens/staff/staff_dashboard.dart';
import 'package:school_app/services/app_state.dart';
import 'package:school_app/services/main_page_info_repository.dart';
import 'package:school_app/services/school_config_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('staff labels remain complete on a narrow phone', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(360, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final appState = AppState();
    addTearDown(appState.dispose);
    final config = SchoolConfigService(
      repository: MainPageInfoRepository(
        baseUrl: 'https://unit.test',
        client: MockClient((request) async => http.Response('{}', 500)),
      ),
    );
    addTearDown(config.dispose);

    await http.runWithClient(() async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: appState),
            ChangeNotifierProvider.value(value: config),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: StaffDashboard(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 250));

      for (final label in [
        'Staff Info',
        'Apply Leave',
        'Swipe\nAttendance',
        'Meeting',
        'Staff Resources',
        'Staff Handbook',
        'To Do Tasks',
        'Student Diary Edit',
      ]) {
        expect(find.text(label), findsOneWidget);
      }

      final staffInfoGrid = find.ancestor(
        of: find.text('Staff Info'),
        matching: find.byType(GridView),
      );
      final grid = tester.widget<GridView>(staffInfoGrid);
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 3);

      final staffInfoText = tester.widget<Text>(find.text('Staff Info'));
      expect(staffInfoText.softWrap, isTrue);
      expect(staffInfoText.overflow, TextOverflow.visible);
      expect(tester.takeException(), isNull);
    }, () => MockClient((request) async => http.Response('{}', 500)));
  });
}
