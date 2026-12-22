import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app/generated/l10n/app_localizations.dart';
import 'package:school_app/routes/app_routes.dart';
import 'package:school_app/screens/admin/know_your_school_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const labels = [
    'Website',
    'School Handbook',
    'Events Calendar',
    'School Resources',
    'Newsletter',
    'Announcement',
    'Demography',
    'Facebook',
    'YouTube',
    'WhatsApp',
    'Instagram',
    'Library',
  ];

  for (final width in [360.0, 390.0, 768.0, 1280.0]) {
    testWidgets('renders complete labels at ${width.toInt()}px', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: KnowYourSchoolPage(),
        ),
      );

      for (final label in labels) {
        final labelFinder = find.text(label);
        expect(labelFinder, findsOneWidget);
        final text = tester.widget<Text>(labelFinder);
        expect(text.maxLines, 2);
        expect(text.softWrap, isTrue);
        expect(text.overflow, TextOverflow.visible);
      }

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(Scaffold)).width, width);
    });
  }

  testWidgets('Know Your School edit tiles pass edit context', (tester) async {
    RouteSettings? openedRoute;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const KnowYourSchoolPage(),
        onGenerateRoute: (settings) {
          openedRoute = settings;
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => const Scaffold(),
          );
        },
      ),
    );

    await tester.tap(find.text('Website'));
    await tester.pumpAndSettle();

    expect(openedRoute?.name, AppRoutes.adminKnowYourSchoolWebsiteEdit);
    expect(openedRoute?.arguments, isA<KnowYourSchoolEditContext>());
  });
}
