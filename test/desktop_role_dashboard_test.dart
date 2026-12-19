import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:school_app/widgets/desktop_role_dashboard.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('desktop role dashboard keeps the requested 32/68 split', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1915, 931);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(
        home: ResponsiveRoleDashboardLayout(
          desktop: true,
          leftPanel: SizedBox.expand(key: ValueKey('left-panel')),
          rightPanel: SizedBox.expand(key: ValueKey('right-panel')),
        ),
      ),
    );

    expect(
      tester.getSize(find.byKey(const ValueKey('left-panel'))).width,
      closeTo(612.8, 0.1),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('right-panel'))).width,
      closeTo(1302.2, 0.1),
    );
  });

  testWidgets('desktop footer is compact and spans below both panels', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1915, 931);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: const DesktopRoleDashboardLayout(
            leftPanel: SizedBox.expand(key: ValueKey('left-panel')),
            rightPanel: SizedBox.expand(key: ValueKey('right-panel')),
          ),
          bottomNavigationBar: DesktopRoleDashboardNavigationBar(
            currentIndex: 0,
            onTap: (_) {},
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
              BottomNavigationBarItem(icon: Icon(Icons.person), label: 'User'),
              BottomNavigationBarItem(icon: Icon(Icons.info), label: 'Help'),
              BottomNavigationBarItem(icon: Icon(Icons.help), label: 'Support'),
              BottomNavigationBarItem(
                icon: Icon(Icons.logout),
                label: 'Logout',
              ),
            ],
          ),
        ),
      ),
    );

    final footer = find.byType(DesktopRoleDashboardNavigationBar);
    expect(tester.getSize(footer), const Size(1915, 68));
    expect(
      tester.getTopLeft(footer).dy,
      closeTo(
        tester.getBottomLeft(find.byKey(const ValueKey('left-panel'))).dy,
        1,
      ),
    );
    expect(
      tester.getTopLeft(footer).dy,
      closeTo(
        tester.getBottomLeft(find.byKey(const ValueKey('right-panel'))).dy,
        1,
      ),
    );

    final iconCenters = [
      Icons.home,
      Icons.person,
      Icons.info,
      Icons.help,
      Icons.logout,
    ].map((icon) => tester.getCenter(find.byIcon(icon)).dx).toList();
    final gaps = [
      for (var index = 1; index < iconCenters.length; index++)
        iconCenters[index] - iconCenters[index - 1],
    ];
    expect(gaps, everyElement(closeTo(383, 1)));
  });

  testWidgets('tablet role dashboard retains its original content', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1024, 768);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(
        home: ResponsiveRoleDashboardLayout(
          desktop: false,
          leftPanel: Text('Original dashboard'),
          rightPanel: Text('Desktop dashboard feed'),
        ),
      ),
    );

    expect(find.text('Original dashboard'), findsOneWidget);
    expect(find.text('Desktop dashboard feed'), findsNothing);
  });
}
