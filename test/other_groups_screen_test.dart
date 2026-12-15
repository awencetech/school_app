import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:school_app/generated/l10n/app_localizations.dart';
import 'package:school_app/routes/app_router.dart';
import 'package:school_app/screens/admin/other_groups_screen.dart';
import 'package:school_app/services/app_state.dart';
import 'package:school_app/services/user_menu_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('List Groups opens Create Group and refreshes after saving', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'auth_user_token': 'admin-test-token',
    });
    final state = AppState();
    await state.initialization;
    await state.setAuthenticatedUser(
      userId: 'admin-test',
      email: 'admin@example.test',
      role: 'admin',
      token: 'admin-test-token',
    );
    addTearDown(state.dispose);

    final groups = <Map<String, dynamic>>[
      {
        'id': 'NCC2022',
        'name': 'NCC2022',
        'type': 'Other',
        'description': 'NCC2022',
        'code': 'NCC2022',
        'status': 'Active',
        'year': '2026',
        'order': 1,
        'students': <dynamic>[],
      },
    ];
    var createRequestCount = 0;

    await http.runWithClient(
      () async {
        AppRouter.markSplashShown();
        await tester.pumpWidget(
          ChangeNotifierProvider<AppState>.value(
            value: state,
            child: ChangeNotifierProvider<UserMenuState>(
              create: (_) => UserMenuState(),
              child: MaterialApp(
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: const OtherGroupsScreen(),
                onGenerateRoute: AppRouter.onGenerateRoute,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('NCC2022'), findsWidgets);
        await tester.tap(find.byTooltip('Create Group'));
        await tester.pumpAndSettle();
        expect(find.text('+ Add Group'), findsOneWidget);

        await tester.tap(find.text('+ Add Group'));
        await tester.pumpAndSettle();
        final fields = find.byType(TextFormField);
        expect(fields, findsNWidgets(5));
        await tester.enterText(fields.at(0), 'Test Group');
        await tester.enterText(fields.at(1), 'test-group-1');
        await tester.enterText(fields.at(2), 'Other');
        await tester.enterText(fields.at(3), 'Test group description');
        await tester.enterText(fields.at(4), '2026');

        final saveButton = find.text('Save Group');
        await tester.ensureVisible(saveButton);
        await tester.tap(saveButton);
        await tester.pumpAndSettle();

        expect(createRequestCount, 1);
        expect(find.text('Test Group'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
      () => MockClient((request) async {
        if (request.method == 'GET' && request.url.path == '/api/groups') {
          return http.Response(jsonEncode(groups), 200);
        }
        if (request.method == 'POST' && request.url.path == '/api/groups') {
          createRequestCount++;
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(request.headers['authorization'], 'Bearer admin-test-token');
          expect(body['name'], 'Test Group');
          expect(body['id'], 'test-group-1');
          expect(body['type'], 'Other');
          final created = <String, dynamic>{
            ...body,
            '_id': 'test-db-id',
            'order': 2,
            'students': <dynamic>[],
          };
          groups.add(created);
          return http.Response(jsonEncode(created), 201);
        }
        return http.Response('Unexpected request', 500);
      }),
    );
  });
}
