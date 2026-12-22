import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app/generated/l10n/app_localizations.dart';
import 'package:school_app/screens/admin/future_event_calendar_page.dart';

void main() {
  testWidgets('Events Calendar renders reference hierarchy', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const FutureEventCalendarPage(
          groupId: 'group-1',
          groupName: 'Class 10A',
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Future Upcoming Events & Reminders'), findsOneWidget);
    expect(find.text('Upcoming List of Events'), findsOneWidget);
    expect(find.text('Events Calendar'), findsOneWidget);
    expect(find.text('Separate Class Timetable Calendar'), findsOneWidget);
    expect(find.text('month'), findsOneWidget);
    expect(find.text('week'), findsOneWidget);
    expect(find.text('day'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
