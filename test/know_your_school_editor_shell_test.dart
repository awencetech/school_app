import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app/generated/l10n/app_localizations.dart';
import 'package:school_app/widgets/know_your_school_editor_shell.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('editor shell stays usable on a narrow phone', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: KnowYourSchoolEditorShell(
          title: 'School Resources',
          icon: Icons.folder_copy_outlined,
          description: 'Organize downloadable school resources.',
          body: Text('Editor content'),
        ),
      ),
    );

    expect(find.text('School Resources'), findsNWidgets(2));
    expect(find.text('Editor content'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('editor shell constrains wide layouts', (tester) async {
    tester.view.physicalSize = const Size(1000, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: KnowYourSchoolEditorShell(
          title: 'Newsletter',
          icon: Icons.newspaper_outlined,
          description: 'Create and publish the school newsletter.',
          body: Text('Editor content'),
        ),
      ),
    );

    final editor = tester.widget<ConstrainedBox>(
      find.byWidgetPredicate(
        (widget) =>
            widget is ConstrainedBox && widget.constraints.maxWidth == 760,
      ),
    );
    expect(editor.constraints.maxWidth, 760);
    expect(tester.takeException(), isNull);
  });
}
