import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:school_app/generated/l10n/app_localizations.dart';
import 'package:school_app/models/support_page_content.dart';
import 'package:school_app/screens/admin/support_page_management_page.dart';
import 'package:school_app/screens/support/support_screen.dart';
import 'package:school_app/services/support_page_service.dart';
import 'package:school_app/utils/support_page_restore.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'auth_user_token': 'backend-app-token',
    });
  });

  test(
    'restore catalog is stable and duplicate matching is case-insensitive',
    () {
      final catalog = existingSupportPageRestoreCatalog();
      expect(catalog, isNotEmpty);
      expect(
        catalog.any((item) => item.title == 'Help and Contact Support'),
        isTrue,
      );

      final restored = catalog.first;
      expect(
        isExistingSupportRestoreItem(
          SupportPageContent(
            id: 'existing',
            title: restored.title.toUpperCase(),
            description: 'Existing content must not be overwritten.',
            category: restored.category.toUpperCase(),
            contactInfo: '',
            helpInfo: '',
          ),
          restored,
        ),
        isTrue,
      );

      final keys = catalog
          .map(
            (item) =>
                '${item.title.trim().toLowerCase()}\u001f${item.category.trim().toLowerCase()}',
          )
          .toSet();
      expect(keys.length, catalog.length);
    },
  );

  testWidgets('public support page displays managed content', (tester) async {
    final service = SupportPageService(
      baseUrl: 'https://school-app.example',
      client: MockClient((request) async {
        expect(request.url.path, '/api/support-page');
        expect(request.headers.containsKey('authorization'), isFalse);
        return http.Response(
          jsonEncode([
            {
              'id': 'support-1',
              'title': 'Managed account help',
              'description': 'Managed account assistance description.',
              'category': 'Account',
              'contactInfo': 'Verified support contact',
              'helpInfo': 'Verified help details',
            },
          ]),
          200,
        );
      }),
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SupportScreen(service: service),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Support Menu'), findsOneWidget);
    expect(find.text('Managed account help'), findsOneWidget);
    expect(
      find.text('Managed account assistance description.'),
      findsOneWidget,
    );
  });

  testWidgets('defaults to Home Menu and filters managed categories', (
    tester,
  ) async {
    final service = SupportPageService(
      baseUrl: 'https://school-app.example',
      client: MockClient((request) async {
        return http.Response(
          jsonEncode([
            {
              'id': 'home-1',
              'title': 'Home help',
              'description': 'Home managed description.',
              'category': 'Home Menu',
              'contactInfo': '',
              'helpInfo': '',
            },
            {
              'id': 'home-1',
              'title': 'Home help duplicate',
              'description': 'Duplicate should not render.',
              'category': 'Home Menu',
              'contactInfo': '',
              'helpInfo': '',
            },
            {
              'id': 'student-1',
              'title': 'Student help',
              'description': 'Student managed description.',
              'category': 'Student Menu',
              'contactInfo': '',
              'helpInfo': '',
            },
          ]),
          200,
        );
      }),
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SupportScreen(service: service),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Home help'), findsOneWidget);
    expect(find.text('Student help'), findsNothing);
    await tester.tap(find.text('Student Menu'));
    await tester.pump();
    expect(find.text('Home help'), findsNothing);
    expect(find.text('Student help'), findsOneWidget);
  });

  test('public list works without an authentication token', () async {
    SharedPreferences.setMockInitialValues({});
    final service = SupportPageService(
      baseUrl: 'https://school-app.example',
      client: MockClient((request) async {
        expect(request.url.path, '/api/support-page');
        expect(request.headers.containsKey('authorization'), isFalse);
        return http.Response(
          jsonEncode([
            {
              'id': 'public-1',
              'title': 'Public help',
              'description': 'Available without login.',
              'category': 'Home Menu',
              'contactInfo': '',
              'helpInfo': '',
            },
          ]),
          200,
        );
      }),
    );

    final items = await service.list();
    expect(items.single.title, 'Public help');
  });

  test('public list does not send authorization', () async {
    final service = SupportPageService(
      baseUrl: 'https://school-app.example',
      client: MockClient((request) async {
        expect(request.url.path, '/api/support-page');
        expect(request.headers.containsKey('authorization'), isFalse);
        return http.Response(
          jsonEncode([
            {
              'id': 'support-1',
              'title': 'Account help',
              'description': 'Help with account access.',
              'category': 'Account',
              'contactInfo': 'support@example.com',
              'helpInfo': 'https://example.com/help',
            },
          ]),
          200,
        );
      }),
    );

    final items = await service.list();

    expect(items, hasLength(1));
    expect(items.single.id, 'support-1');
    expect(items.single.category, 'Account');
  });

  testWidgets('loads, retries, adds, and edits support content', (
    tester,
  ) async {
    var getCalls = 0;
    var created = false;
    var updated = false;
    final client = MockClient((request) async {
      if (request.method == 'GET') {
        getCalls++;
        if (getCalls <= 3) {
          return http.Response('{"message":"temporary server failure"}', 500);
        }
        if (updated) {
          return http.Response(
            jsonEncode([
              {
                'id': 'support-1',
                'title': 'Updated account help',
                'description': 'Help with account access.',
                'category': 'Account',
                'contactInfo': 'support@example.com',
                'helpInfo': 'https://example.com/help',
              },
            ]),
            200,
          );
        }
        if (created) {
          return http.Response(
            jsonEncode([
              {
                'id': 'support-1',
                'title': 'Account help',
                'description': 'Help with account access.',
                'category': 'Account',
                'contactInfo': 'support@example.com',
                'helpInfo': 'https://example.com/help',
              },
            ]),
            200,
          );
        }
        return http.Response('[]', 200);
      }
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      if (request.method == 'POST') {
        created = true;
        return http.Response(jsonEncode({'id': 'support-1', ...body}), 201);
      }
      if (request.method == 'PUT') {
        updated = true;
        return http.Response(jsonEncode({'id': 'support-1', ...body}), 200);
      }
      return http.Response('{"success":true}', 200);
    });

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SupportPageManagementPage(
          service: SupportPageService(
            baseUrl: 'https://school-app.example',
            client: client,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.textContaining('temporary server failure'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(
      find.text('No support page content has been added yet.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Add support content'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Support title'),
      'Account help',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description'),
      'Help with account access.',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Category'),
      'Account',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Account help'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Support title'),
      'Updated account help',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Updated account help'), findsOneWidget);
  });

  test('creates, updates, and deletes support page content', () async {
    final requests = <http.BaseRequest>[];
    final service = SupportPageService(
      baseUrl: 'https://school-app.example',
      client: MockClient((request) async {
        requests.add(request);
        final requestBody = request.body;
        if (request.method == 'POST') {
          return http.Response(
            jsonEncode({'id': 'support-1', ...jsonDecode(requestBody)}),
            201,
          );
        }
        if (request.method == 'PUT') {
          return http.Response(
            jsonEncode({'id': 'support-1', ...jsonDecode(requestBody)}),
            200,
          );
        }
        return http.Response('{"success":true}', 200);
      }),
    );

    const item = SupportPageContent(
      id: '',
      title: 'Account help',
      description: 'Help with account access.',
      category: 'Account',
      contactInfo: 'support@example.com',
      helpInfo: 'https://example.com/help',
    );

    final created = await service.create(item);
    await service.update(created);
    await service.delete(created.id);

    expect(requests.map((request) => request.method), [
      'POST',
      'PUT',
      'DELETE',
    ]);
  });
}
