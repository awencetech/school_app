import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:school_app/generated/l10n/app_localizations.dart';
import 'package:school_app/models/school_resource.dart';
import 'package:school_app/services/app_state.dart';
import 'package:school_app/services/school_resource_service.dart';
import 'package:school_app/screens/student/student_menu_screen.dart';
import 'package:school_app/screens/student/student_resources_page.dart';

class _ResourceService extends SchoolResourceService {
  _ResourceService({this.items = const [], this.onLoad});

  final List<SchoolResource> items;
  final Future<List<SchoolResource>> Function()? onLoad;
  int calls = 0;

  @override
  Future<List<SchoolResource>> getResources([String? groupId]) async {
    calls++;
    return onLoad == null ? items : await onLoad!();
  }
}

void main() {
  testWidgets('student resources menu opens the authenticated resource list', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.initialization;
    await state.setAuthenticatedUser(
      userId: 'student-100',
      email: 'student@example.test',
      role: 'student',
    );
    addTearDown(state.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const StudentMenuScreen(),
          onGenerateRoute: (settings) => MaterialPageRoute<void>(
            settings: settings,
            builder: (_) =>
                StudentResourcesPage(resourceService: _ResourceService()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Student Resources'));
    await tester.tap(find.text('Student Resources'));
    await tester.pumpAndSettle();

    expect(find.byType(StudentResourcesPage), findsOneWidget);
    expect(find.text('No published resources are available.'), findsOneWidget);
    expect(find.text('Add'), findsNothing);
    expect(find.text('Create'), findsNothing);
    expect(find.text('Upload'), findsNothing);
  });

  testWidgets('resource loading resolves to distinct entries', (tester) async {
    final resources = Completer<List<SchoolResource>>();
    await tester.pumpWidget(
      MaterialApp(
        home: StudentResourcesPage(
          resourceService: _ResourceService(onLoad: () => resources.future),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('No published resources are available.'), findsNothing);

    resources.complete(const [
      SchoolResource(
        heading: 'Math',
        date: '2026-12-01',
        resourceName: 'Algebra',
      ),
      SchoolResource(
        heading: 'Science',
        date: '2026-11-30',
        resourceName: 'Physics',
      ),
    ]);
    await tester.pumpAndSettle();
    expect(find.text('Math'), findsOneWidget);
    expect(find.text('Science'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Math')).dy,
      lessThan(tester.getTopLeft(find.text('Science')).dy),
    );
  });

  testWidgets('resource error retries and invalid attachment is unavailable', (
    tester,
  ) async {
    var attempts = 0;
    final service = _ResourceService(
      onLoad: () async {
        attempts++;
        if (attempts == 1) throw StateError('Resource service unavailable');
        return const [
          SchoolResource(
            heading: 'Invalid resource',
            date: '2026-12-01',
            resourceName: 'No valid file',
            imageUrl: 'javascript:alert(1)',
          ),
        ];
      },
    );
    await tester.pumpWidget(
      MaterialApp(home: StudentResourcesPage(resourceService: service)),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Resource service unavailable'), findsOneWidget);
    await tester.tap(find.text('Retry student resources'));
    await tester.pumpAndSettle();

    expect(find.text('No attachment'), findsOneWidget);
    expect(find.text('Open attachment'), findsNothing);
    expect(attempts, 2);
  });

  testWidgets('resource opens only the valid attachment on its own row', (
    tester,
  ) async {
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    final calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      calls.add(call);
      return true;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: StudentResourcesPage(
          resourceService: _ResourceService(
            items: const [
              SchoolResource(
                heading: 'First',
                date: '2026-12-01',
                resourceName: 'First file',
                imageUrl: '/uploads/first.pdf',
              ),
              SchoolResource(
                heading: 'Second',
                date: '2026-11-30',
                resourceName: 'Second file',
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Open attachment'), findsOneWidget);
    expect(find.text('No attachment'), findsOneWidget);
    await tester.tap(find.text('Open attachment'));
    await tester.pumpAndSettle();

    expect(calls, hasLength(1));
    expect(
      calls.single.arguments['url'],
      'https://school-backend-staging.onrender.com/uploads/first.pdf',
    );
  });
}
