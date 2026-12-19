import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app/routes/app_route_access_guard.dart';
import 'package:school_app/routes/app_router.dart';
import 'package:school_app/routes/app_routes.dart';
import 'package:school_app/screens/staff/staff_handbook_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Student handbook route opens the read-only handbook view', (
    tester,
  ) async {
    AppRouter.markSplashShown();
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SizedBox.shrink())),
    );
    final context = tester.element(find.byType(SizedBox));
    final route =
        AppRouter.onGenerateRoute(
              const RouteSettings(name: AppRoutes.studentDashboardHandbook),
            )
            as PageRouteBuilder<void>;
    final guardedPage =
        route.pageBuilder(
              context,
              const AlwaysStoppedAnimation<double>(1),
              const AlwaysStoppedAnimation<double>(0),
            )
            as AppRouteAccessGuard;

    expect(guardedPage.allowedRoles, const {'student'});
    expect(guardedPage.child, isA<StaffHandbookPage>());
    expect((guardedPage.child as StaffHandbookPage).studentView, isTrue);
    expect(AppRouter.allowedRolesForRoute(AppRoutes.staffHandbook), const {
      'staff',
    });
  });
}
