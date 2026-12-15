import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:school_app/generated/l10n/app_localizations.dart';
import 'package:school_app/services/app_state.dart';
import 'package:school_app/screens/student/student_fee_information_page.dart';
import 'package:school_app/screens/student/student_menu_screen.dart';

void main() {
  testWidgets('fee information tile opens a safe empty state', (tester) async {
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
            builder: (_) => const StudentFeeInformationPage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Fee Information'));
    await tester.tap(find.text('Fee Information'));
    await tester.pumpAndSettle();
    expect(find.byType(StudentFeeInformationPage), findsOneWidget);
    expect(
      find.text(
        'Fee details are not available for student accounts in this app yet.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('MOHAMED'), findsNothing);
    expect(find.textContaining('Outstanding:'), findsNothing);
  });
}
