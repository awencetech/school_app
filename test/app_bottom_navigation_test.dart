import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:school_app/generated/l10n/app_localizations.dart';
import 'package:school_app/routes/app_routes.dart';
import 'package:school_app/services/app_state.dart';
import 'package:school_app/widgets/navigation/app_bottom_navigation.dart';

Future<AppState> _createStudentState() async {
  SharedPreferences.setMockInitialValues({});
  final state = AppState();
  await state.initialization;
  await state.setAuthenticatedUser(
    userId: 'student-100',
    email: 'student@example.test',
    role: 'student',
    token: 'test-token',
  );
  return state;
}

Widget _navigationHarness(AppState state) =>
    ChangeNotifierProvider<AppState>.value(
      value: state,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        onGenerateInitialRoutes: (_) => [
          MaterialPageRoute<void>(
            settings: const RouteSettings(name: AppRoutes.studentDashboardInfo),
            builder: (_) => const _StudentDestinationPage(),
          ),
        ],
        onGenerateRoute: (settings) {
          if (settings.name == AppRoutes.main) {
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => const _MainDestinationPage(),
            );
          }
          if (settings.name == AppRoutes.studentDashboardInfo) {
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => const _StudentDestinationPage(),
            );
          }
          return null;
        },
      ),
    );

class _StudentDestinationPage extends StatelessWidget {
  const _StudentDestinationPage();

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(child: Text('Student destination')),
    bottomNavigationBar: AppBottomNavigation(),
  );
}

class _MainDestinationPage extends StatelessWidget {
  const _MainDestinationPage();

  @override
  Widget build(BuildContext context) => Consumer<AppState>(
    builder: (context, state, _) => Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Main destination ${state.bottomNavIndex}'),
            TextButton(
              onPressed: () => Navigator.of(
                context,
              ).pushNamed(AppRoutes.studentDashboardInfo),
              child: const Text('Return to student destination'),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(lastItemOpensLogin: true),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('student page footer opens the selected main destination', (
    tester,
  ) async {
    final state = await _createStudentState();
    addTearDown(state.dispose);
    await tester.pumpWidget(_navigationHarness(state));
    await tester.pumpAndSettle();

    const destinations = <(String, int)>[
      ('Home', 0),
      ('School', 1),
      ('Explore', 2),
      ('Support', 3),
    ];

    for (final (label, index) in destinations) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(
        find.text('Main destination $index'),
        findsOneWidget,
        reason: label,
      );

      if (index != destinations.last.$2) {
        await tester.tap(find.text('Return to student destination'));
        await tester.pumpAndSettle();
      }
    }
  });
}
