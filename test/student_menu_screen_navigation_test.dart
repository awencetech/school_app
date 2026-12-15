import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:school_app/generated/l10n/app_localizations.dart';
import 'package:school_app/models/school_resource.dart';
import 'package:school_app/models/student_attendance.dart';
import 'package:school_app/models/student_ptm.dart';
import 'package:school_app/models/parent_observation.dart';
import 'package:school_app/routes/app_router.dart';
import 'package:school_app/routes/app_routes.dart';
import 'package:school_app/services/app_state.dart';
import 'package:school_app/services/school_resource_service.dart';
import 'package:school_app/services/student_attendance_service.dart';
import 'package:school_app/services/student_ptm_service.dart';
import 'package:school_app/services/student_request_service.dart';
import 'package:school_app/services/student_service.dart';
import 'package:school_app/services/parent_observation_service.dart';
import 'package:school_app/screens/student/student_attendance_page.dart';
import 'package:school_app/screens/student/student_achievements_awards_page.dart';
import 'package:school_app/screens/student/student_diary_page.dart';
import 'package:school_app/screens/student/student_exam_results_page.dart';
import 'package:school_app/screens/student/student_fee_information_page.dart';
import 'package:school_app/screens/student/student_medical_page.dart';
import 'package:school_app/screens/student/student_menu_screen.dart';
import 'package:school_app/screens/student/student_ptm_page.dart';
import 'package:school_app/screens/student/student_resources_page.dart';
import 'package:school_app/screens/student/student_uniform_request_page.dart';
import 'package:school_app/widgets/help_menu_screen.dart';
import 'package:school_app/screens/support/support_screen.dart';

class _ProfileService extends StudentService {
  int calls = 0;
  String? lastToken;

  @override
  Future<StudentRecord> getCurrentProfile({required String token}) async {
    calls++;
    lastToken = token;
    return _testStudent();
  }
}

class _SparseProfileService extends StudentService {
  @override
  Future<StudentRecord> getCurrentProfile({required String token}) async =>
      const StudentRecord(
        name: '',
        className: '',
        section: '',
        studentId: '',
        admissionNumber: '',
        parentName: '',
        mobileNumber: '',
        address: '',
        about: '',
        hobbies: '',
        role: 'student',
      );
}

StudentRecord _testStudent() => const StudentRecord(
  name: 'Test Student',
  className: 'Class 10',
  section: 'A',
  studentId: 'S-100',
  admissionNumber: 'A-100',
  parentName: 'Test Parent',
  mobileNumber: '0000000000',
  address: 'Test address',
  about: '',
  hobbies: '',
  role: 'student',
);

ParentObservation _testDiaryRecord({String detail = 'Completed homework'}) =>
    ParentObservation(
      studentId: 'student-100',
      studentName: 'Test Student',
      groupId: 'class-10-a',
      date: '2026-12-14',
      diaryDetails: detail,
    );

class _RetryProfileService extends StudentService {
  int attempts = 0;

  @override
  Future<StudentRecord> getCurrentProfile({required String token}) async {
    attempts++;
    if (attempts == 1) throw StateError('Service unavailable');
    return _testStudent();
  }
}

class _PendingProfileService extends StudentService {
  _PendingProfileService(this.profile);

  final Future<StudentRecord> profile;

  @override
  Future<StudentRecord> getCurrentProfile({required String token}) => profile;
}

class _AttendanceService extends StudentAttendanceService {
  _AttendanceService({this.onLoad});

  final Future<List<StudentAttendance>> Function()? onLoad;
  int calls = 0;

  @override
  Future<List<StudentAttendance>> getReport({
    String? fromDate,
    String? toDate,
    String? className,
    String? studentId,
    String? status,
  }) async {
    calls++;
    return onLoad == null ? const [] : await onLoad!();
  }
}

class _RequestService extends StudentRequestService {
  Completer<void>? completion;
  Object? failure;
  int calls = 0;
  String? requestType;
  String? title;
  String? description;

  @override
  Future<void> createRequest({
    required String requestType,
    required String title,
    required String description,
  }) async {
    calls++;
    this.requestType = requestType;
    this.title = title;
    this.description = description;
    if (completion != null) await completion!.future;
    if (failure != null) throw failure!;
  }
}

class _ResourceService extends SchoolResourceService {
  _ResourceService(this.items);

  final List<SchoolResource> items;

  @override
  Future<List<SchoolResource>> getResources([String? groupId]) async => items;
}

class _PtmService extends StudentPtmService {
  _PtmService(this.items, {this.onLoad});

  final List<StudentPtm> items;
  final Future<List<StudentPtm>> Function()? onLoad;

  @override
  Future<List<StudentPtm>> getPtms() async =>
      onLoad == null ? items : await onLoad!();
}

class _DiaryService extends ParentObservationService {
  _DiaryService({this.onLoad});

  final Future<ParentObservation?> Function()? onLoad;
  int calls = 0;

  @override
  Future<ParentObservation?> getForStudentDate({required String date}) async {
    calls++;
    return onLoad == null ? null : await onLoad!();
  }
}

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

Widget _menuHarness(AppState state, {bool actualUnsupportedRoutes = false}) =>
    ChangeNotifierProvider<AppState>.value(
      value: state,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        StudentMenuScreen(profileService: _ProfileService()),
                  ),
                ),
                child: const Text('Open Student Menu'),
              ),
            ),
          ),
        ),
        onGenerateRoute: (settings) => MaterialPageRoute<void>(
          settings: settings,
          builder: (context) {
            if (actualUnsupportedRoutes) {
              return switch (settings.name) {
                AppRoutes.studentMenuExamScore =>
                  const StudentExamResultsPage(),
                AppRoutes.studentMenuAchievementAwards =>
                  const StudentAchievementsAwardsPage(),
                AppRoutes.studentMenuFeeInformation =>
                  const StudentFeeInformationPage(),
                AppRoutes.studentMenuSizeUniformOrdering =>
                  const StudentUniformRequestPage(),
                AppRoutes.studentMenuMedical => const StudentMedicalPage(),
                _ => Scaffold(
                  body: Center(child: Text(settings.name ?? 'Unnamed route')),
                ),
              };
            }
            return Scaffold(
              appBar: AppBar(
                leading: IconButton(
                  tooltip: 'Route back',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                ),
              ),
              body: Center(child: Text(settings.name ?? 'Unnamed route')),
            );
          },
        ),
      ),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('all ten menu tiles open their registered student destinations', (
    tester,
  ) async {
    final state = await _createStudentState();
    addTearDown(state.dispose);
    await tester.pumpWidget(_menuHarness(state));
    await tester.tap(find.text('Open Student Menu'));
    await tester.pumpAndSettle();

    final destinations = <(String, String)>[
      ('Student Info', AppRoutes.studentMenuStudentInfo),
      ('Attendance / Apply Leave', AppRoutes.studentMenuApplyLeave),
      ('Exam Score', AppRoutes.studentMenuExamScore),
      ('Student Diary', AppRoutes.studentMenuStudentDiary),
      ('Achievements', AppRoutes.studentMenuAchievementAwards),
      ('Fee Information', AppRoutes.studentMenuFeeInformation),
      ('Size & Uniform', AppRoutes.studentMenuSizeUniformOrdering),
      ('Medical', AppRoutes.studentMenuMedical),
      ('Student Resources', AppRoutes.studentMenuStudentResources),
      ('PTM Status', AppRoutes.studentMenuPtmStatus),
    ];

    for (final (label, destination) in destinations) {
      final tile = find.text(label);
      await tester.ensureVisible(tile);
      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(find.text(destination), findsOneWidget, reason: label);
      await tester.tap(find.byTooltip('Route back'));
      await tester.pumpAndSettle();
    }

    for (final icon in [
      Icons.info_outline,
      Icons.calendar_today,
      Icons.bar_chart,
      Icons.menu_book,
      Icons.emoji_events,
      Icons.payments,
      Icons.checkroom,
      Icons.medical_services,
      Icons.folder,
      Icons.assignment_turned_in,
      Icons.home,
      Icons.person,
      Icons.info,
      Icons.help,
      Icons.logout,
    ]) {
      expect(find.byIcon(icon), findsWidgets);
    }
    expect(find.text('Feedback'), findsNothing);
    expect(find.text('Pick Up'), findsNothing);
  });

  testWidgets('all 16 visible controls expose labeled tap semantics', (
    tester,
  ) async {
    final state = await _createStudentState();
    addTearDown(state.dispose);
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(_menuHarness(state));
    await tester.tap(find.text('Open Student Menu'));
    await tester.pumpAndSettle();

    for (final label in [
      'Back',
      'Student Info',
      'Attendance / Apply Leave',
      'Exam Score',
      'Student Diary',
      'Achievements',
      'Fee Information',
      'Size & Uniform',
      'Medical',
      'Student Resources',
      'PTM Status',
      'Home',
      'User',
      'Help',
      'Support',
      'Logout',
    ]) {
      final semanticFinder = find.bySemanticsLabel(
        RegExp('^${RegExp.escape(label)}'),
      );
      expect(semanticFinder, findsOneWidget, reason: label);
      final node = tester.getSemantics(semanticFinder);
      expect(
        node.getSemanticsData().hasAction(SemanticsAction.tap),
        isTrue,
        reason: label,
      );
    }
    semantics.dispose();
  });

  testWidgets(
    'all unsupported student destinations show capability limits without actions',
    (tester) async {
      final state = await _createStudentState();
      addTearDown(state.dispose);
      await tester.pumpWidget(
        _menuHarness(state, actualUnsupportedRoutes: true),
      );
      await tester.tap(find.text('Open Student Menu'));
      await tester.pumpAndSettle();

      const destinations = <(String, String)>[
        (
          'Exam Score',
          'Exam results are not available for student accounts in this app yet.',
        ),
        (
          'Achievements',
          'Student-specific achievements are not available in this app yet.',
        ),
        (
          'Fee Information',
          'Fee details are not available for student accounts in this app yet.',
        ),
        (
          'Size & Uniform',
          'Uniform information and ordering are not available for student accounts yet.',
        ),
        (
          'Medical',
          'Student medical information is not available through this app.',
        ),
      ];

      for (final (label, unavailableMessage) in destinations) {
        await tester.ensureVisible(find.text(label));
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(find.text(unavailableMessage), findsOneWidget, reason: label);
        expect(find.byType(TextField), findsNothing, reason: label);
        expect(find.byType(OutlinedButton), findsNothing, reason: label);
        expect(find.byType(FilledButton), findsNothing, reason: label);
        expect(find.byType(TabBar), findsNothing, reason: label);
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
      }
    },
  );

  testWidgets('menu cards and footer items keep their exact order', (
    tester,
  ) async {
    final state = await _createStudentState();
    addTearDown(state.dispose);
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_menuHarness(state));
    await tester.tap(find.text('Open Student Menu'));
    await tester.pumpAndSettle();

    const expectedCards = [
      'Student Info',
      'Attendance / Apply Leave',
      'Exam Score',
      'Student Diary',
      'Achievements',
      'Fee Information',
      'Size & Uniform',
      'Medical',
      'Student Resources',
      'PTM Status',
    ];
    final actualCards = tester
        .widgetList<Text>(
          find.descendant(
            of: find.byType(GridView),
            matching: find.byType(Text),
          ),
        )
        .map((text) => text.data)
        .whereType<String>()
        .where(expectedCards.contains)
        .toList();
    expect(actualCards, expectedCards);

    final navigation = tester.widget<BottomNavigationBar>(
      find.byType(BottomNavigationBar),
    );
    expect(navigation.items.map((item) => item.label).toList(), [
      'Home',
      'User',
      'Help',
      'Support',
      'Logout',
    ]);
  });

  testWidgets('embedded student menu omits Feedback and Pick Up', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: StudentMenuScreen(name: 'Roster Student')),
    );

    expect(find.text('Feedback'), findsNothing);
    expect(find.text('Pick Up'), findsNothing);
    expect(find.text('Student Info'), findsOneWidget);
    expect(find.text('PTM Status'), findsOneWidget);
  });

  testWidgets('profile card displays authenticated profile data', (
    tester,
  ) async {
    final state = await _createStudentState();
    addTearDown(state.dispose);
    final profileService = _ProfileService();
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: StudentMenuScreen(profileService: profileService),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Test Student'), findsOneWidget);
    expect(find.text('Student ID: S-100'), findsOneWidget);
    expect(find.text('Admission No.: A-100'), findsOneWidget);
    expect(find.text('Class: Class 10 - A'), findsOneWidget);
    expect(profileService.calls, 1);
    expect(profileService.lastToken, 'test-token');
  });

  testWidgets('missing profile fields do not render placeholder identity', (
    tester,
  ) async {
    final state = await _createStudentState();
    addTearDown(state.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: StudentMenuScreen(profileService: _SparseProfileService()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Student', skipOffstage: false), findsNothing);
    expect(find.textContaining('Student ID:'), findsNothing);
    expect(find.textContaining('Admission No.:'), findsNothing);
    expect(find.textContaining('Class:'), findsNothing);
  });

  testWidgets('unauthenticated menu does not request or invent a profile', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.initialization;
    addTearDown(state.dispose);
    final profileService = _ProfileService();

    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: MaterialApp(
          home: StudentMenuScreen(profileService: profileService),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(profileService.calls, 0);
    expect(
      find.text('Sign in with a student account to load your profile.'),
      findsOneWidget,
    );
    expect(find.text('Test Student'), findsNothing);
  });

  testWidgets('profile card shows loading placeholders while profile loads', (
    tester,
  ) async {
    final state = await _createStudentState();
    addTearDown(state.dispose);
    final profile = Completer<StudentRecord>();
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: StudentMenuScreen(
            profileService: _PendingProfileService(profile.future),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    profile.complete(_testStudent());
    await tester.pumpAndSettle();
    expect(find.text('Test Student'), findsOneWidget);
  });

  testWidgets('profile error offers retry and reloads the profile', (
    tester,
  ) async {
    final state = await _createStudentState();
    addTearDown(state.dispose);
    final profileService = _RetryProfileService();
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: StudentMenuScreen(profileService: profileService),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Service unavailable'), findsOneWidget);
    await tester.tap(find.text('Retry student profile'));
    await tester.pumpAndSettle();
    expect(find.text('Test Student'), findsOneWidget);
    expect(profileService.attempts, 2);
  });

  testWidgets('back button returns to the previous page', (tester) async {
    final state = await _createStudentState();
    addTearDown(state.dispose);
    await tester.pumpWidget(_menuHarness(state));
    await tester.tap(find.text('Open Student Menu'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Open Student Menu'), findsOneWidget);
  });

  testWidgets('back button falls back to Student Dashboard when opened alone', (
    tester,
  ) async {
    final state = await _createStudentState();
    addTearDown(state.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: StudentMenuScreen(profileService: _ProfileService()),
          onGenerateRoute: (settings) => MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => Scaffold(
              body: Center(child: Text(settings.name ?? 'Unnamed route')),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text(AppRoutes.studentDashboard), findsOneWidget);
  });

  testWidgets('footer actions open Home and User and show Help and Support', (
    tester,
  ) async {
    final state = await _createStudentState();
    addTearDown(state.dispose);
    await tester.pumpWidget(_menuHarness(state));
    await tester.tap(find.text('Open Student Menu'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('User'));
    await tester.pumpAndSettle();
    expect(find.text(AppRoutes.studentDashboardInfo), findsOneWidget);
    await tester.tap(find.byTooltip('Route back'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<BottomNavigationBar>(find.byType(BottomNavigationBar))
          .currentIndex,
      0,
    );

    await tester.tap(find.text('Help'));
    await tester.pumpAndSettle();
    expect(find.byType(HelpMenuScreen), findsOneWidget);
    await tester.tap(find.text('Support'));
    await tester.pumpAndSettle();
    expect(find.byType(SupportScreen), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text(AppRoutes.studentDashboard), findsOneWidget);
  });

  testWidgets('logout asks for confirmation and returns to Login on confirm', (
    tester,
  ) async {
    final state = await _createStudentState();
    addTearDown(state.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: StudentMenuScreen(profileService: _ProfileService()),
          onGenerateRoute: (settings) => MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => Scaffold(
              body: Text(
                settings.name == AppRoutes.main ? 'Login' : settings.name ?? '',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm Logout'), findsOneWidget);
    await tester.tap(find.text('Yes, Logout'));
    await tester.pumpAndSettle();

    expect(state.isLoggedIn, isFalse);
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('menu logout cancel preserves the session and menu page', (
    tester,
  ) async {
    final state = await _createStudentState();
    addTearDown(state.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: StudentMenuScreen(profileService: _ProfileService()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();
    expect(find.text('Stay signed in'), findsOneWidget);
    await tester.tap(find.text('Stay signed in'));
    await tester.pumpAndSettle();

    expect(state.isLoggedIn, isTrue);
    expect(find.text('Student Services'), findsOneWidget);
    expect(find.text('Confirm Logout'), findsNothing);
  });

  for (final width in [360.0, 390.0, 768.0, 1280.0]) {
    testWidgets('student menu fits at ${width.toInt()}px without overflow', (
      tester,
    ) async {
      final state = await _createStudentState();
      addTearDown(state.dispose);
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ChangeNotifierProvider<AppState>.value(
          value: state,
          child: MaterialApp(
            home: StudentMenuScreen(profileService: _ProfileService()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Student Services'), findsOneWidget);
      final grid = tester.widget<GridView>(find.byType(GridView));
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(
        delegate.crossAxisCount,
        width < 520
            ? 3
            : width < 900
            ? 4
            : 5,
      );
      expect(delegate.crossAxisSpacing, 8);
      expect(delegate.mainAxisSpacing, 8);
      expect(delegate.mainAxisExtent, 132);
      expect(tester.takeException(), isNull);
    });
  }

  for (final scale in [1.3, 2.0]) {
    testWidgets('student menu supports ${scale}x text at 360px', (
      tester,
    ) async {
      final state = await _createStudentState();
      addTearDown(state.dispose);
      tester.view.physicalSize = const Size(360, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ChangeNotifierProvider<AppState>.value(
          value: state,
          child: MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: StudentMenuScreen(profileService: _ProfileService()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final grid = tester.widget<GridView>(find.byType(GridView));
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, scale >= 1.5 ? 2 : 3);
      expect(delegate.mainAxisExtent, greaterThanOrEqualTo(132));
      expect(find.text('Attendance / Apply Leave'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('embedded resource page displays resources from its service', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: StudentResourcesPage(
          resourceService: _ResourceService(const [
            SchoolResource(
              heading: 'Math notes',
              date: '2026-12-01',
              resourceName: 'Algebra chapter',
            ),
          ]),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Math notes'), findsOneWidget);
    expect(find.text('Algebra chapter'), findsOneWidget);
    expect(find.text('No attachment'), findsOneWidget);
  });

  testWidgets('attendance loading resolves into distinct rows in API order', (
    tester,
  ) async {
    final state = await _createStudentState();
    addTearDown(state.dispose);
    final records = Completer<List<StudentAttendance>>();
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: MaterialApp(
          home: StudentAttendancePage(
            attendanceService: _AttendanceService(onLoad: () => records.future),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('No attendance records are available.'), findsNothing);
    expect(find.textContaining('2026-12-02'), findsNothing);

    records.complete([
      const StudentAttendance(
        studentId: 'student-100',
        studentName: 'Test Student',
        admissionNumber: 'A-100',
        className: 'Class 10',
        section: 'A',
        attendanceDate: '2026-12-02',
        present: true,
        status: 'Present',
      ),
      const StudentAttendance(
        studentId: 'student-100',
        studentName: 'Test Student',
        admissionNumber: 'A-100',
        className: 'Class 10',
        section: 'A',
        attendanceDate: '2026-12-01',
        present: false,
        status: 'Absent',
      ),
    ]);
    await tester.pumpAndSettle();

    final laterRecord = find.textContaining('2026-12-02');
    final earlierRecord = find.textContaining('2026-12-01');
    expect(laterRecord, findsOneWidget);
    expect(earlierRecord, findsOneWidget);
    expect(
      tester.getTopLeft(laterRecord).dy,
      lessThan(tester.getTopLeft(earlierRecord).dy),
    );
  });

  testWidgets('attendance error has retry and preserves exact empty state', (
    tester,
  ) async {
    final state = await _createStudentState();
    addTearDown(state.dispose);
    var attempts = 0;
    final service = _AttendanceService(
      onLoad: () async {
        attempts++;
        if (attempts == 1) throw StateError('Attendance unavailable');
        return const [];
      },
    );
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: MaterialApp(
          home: StudentAttendancePage(attendanceService: service),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Attendance unavailable'), findsOneWidget);
    await tester.tap(find.text('Retry attendance'));
    await tester.pumpAndSettle();

    expect(find.text('No attendance records are available.'), findsOneWidget);
    expect(attempts, 2);
  });

  testWidgets('leave submission stays pending and confirms only once', (
    tester,
  ) async {
    final state = await _createStudentState();
    addTearDown(state.dispose);
    final request = _RequestService()..completion = Completer<void>();
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: MaterialApp(
          home: StudentAttendancePage(
            attendanceService: _AttendanceService(),
            requestService: request,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply Leave'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('From: Select date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('To: Select date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Family appointment');

    await tester.tap(find.text('Submit request'));
    await tester.pump();
    final submitButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Submitting…'),
    );
    expect(submitButton.onPressed, isNull);
    expect(request.calls, 1);
    expect(find.text('Leave request submitted for review.'), findsNothing);

    request.completion!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Leave request submitted for review.'), findsOneWidget);
    expect(request.calls, 1);
  });

  testWidgets('leave submission failure shows error without success', (
    tester,
  ) async {
    final state = await _createStudentState();
    addTearDown(state.dispose);
    final request = _RequestService()..failure = StateError('Request rejected');
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: MaterialApp(
          home: StudentAttendancePage(
            attendanceService: _AttendanceService(),
            requestService: request,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply Leave'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('From: Select date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('To: Select date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Family appointment');
    await tester.tap(find.text('Submit request'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Request rejected'), findsOneWidget);
    expect(find.text('Leave request submitted for review.'), findsNothing);
    expect(request.calls, 1);
  });

  testWidgets('diary loading resolves to exact empty copy', (tester) async {
    final records = Completer<ParentObservation?>();
    await tester.pumpWidget(
      MaterialApp(
        home: StudentDiaryPage(
          diaryService: _DiaryService(onLoad: () => records.future),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('No diary entries are available.'), findsNothing);

    records.complete(null);
    await tester.pumpAndSettle();
    expect(find.text('No diary entries are available.'), findsOneWidget);
  });

  testWidgets('diary error retries and displays the returned entry', (
    tester,
  ) async {
    var attempts = 0;
    final service = _DiaryService(
      onLoad: () async {
        attempts++;
        if (attempts == 1) throw StateError('Diary unavailable');
        return _testDiaryRecord();
      },
    );
    await tester.pumpWidget(
      MaterialApp(home: StudentDiaryPage(diaryService: service)),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Diary unavailable'), findsOneWidget);
    await tester.tap(find.text('Retry student diary'));
    await tester.pumpAndSettle();

    expect(
      find.text('Diary entry for Test Student on 2026-12-14'),
      findsOneWidget,
    );
    expect(attempts, 2);
  });

  testWidgets('PTM loading resolves to exact empty copy', (tester) async {
    final state = await _createStudentState();
    addTearDown(state.dispose);
    final meetings = Completer<List<StudentPtm>>();
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: MaterialApp(
          home: StudentPtmPage(
            ptmService: _PtmService(const [], onLoad: () => meetings.future),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Loading PTM...'), findsOneWidget);
    expect(find.text('No PTM meetings are available.'), findsNothing);

    meetings.complete(const []);
    await tester.pumpAndSettle();
    expect(find.text('No PTM meetings are available.'), findsOneWidget);
  });

  testWidgets('PTM retry preserves distinct backend rows and statuses', (
    tester,
  ) async {
    final state = await _createStudentState();
    addTearDown(state.dispose);
    var attempts = 0;
    final service = _PtmService(
      const [],
      onLoad: () async {
        attempts++;
        if (attempts == 1) throw StateError('PTM unavailable');
        return const [
          StudentPtm(
            id: 'ptm-1',
            title: 'First meeting',
            message: 'First',
            className: 'Class 10',
            section: 'A',
            date: '2026-12-20',
            time: '10:00 AM',
            venue: 'Room 4',
            instructions: '',
            imageUrl: '',
            status: 'Confirmed',
            createdBy: 'teacher-1',
          ),
          StudentPtm(
            id: 'ptm-2',
            title: 'Second meeting',
            message: 'Second',
            className: 'Class 10',
            section: 'A',
            date: '2026-12-19',
            time: '11:00 AM',
            venue: 'Room 5',
            instructions: '',
            imageUrl: '',
            status: 'Pending',
            createdBy: 'teacher-2',
          ),
        ];
      },
    );
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: MaterialApp(home: StudentPtmPage(ptmService: service)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('PTM unavailable'), findsOneWidget);
    await tester.tap(find.text('Retry PTM status'));
    await tester.pumpAndSettle();

    final first = find.text('First meeting');
    final second = find.text('Second meeting');
    expect(first, findsOneWidget);
    expect(second, findsOneWidget);
    expect(find.text('Status: Confirmed'), findsOneWidget);
    expect(find.text('Status: Pending'), findsOneWidget);
    expect(tester.getTopLeft(first).dy, lessThan(tester.getTopLeft(second).dy));
  });

  testWidgets('PTM destination displays the backend-provided meeting status', (
    tester,
  ) async {
    final state = await _createStudentState();
    addTearDown(state.dispose);
    final service = _PtmService(const [
      StudentPtm(
        id: 'ptm-1',
        title: 'Family meeting',
        message: 'Meet with the class teacher.',
        className: 'Class 10',
        section: 'A',
        date: '2026-12-20',
        time: '10:00 AM',
        venue: 'Room 4',
        instructions: '',
        imageUrl: '',
        status: 'Active',
        createdBy: 'teacher-1',
      ),
    ]);

    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: StudentPtmPage(ptmService: service),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Family meeting'), findsOneWidget);
    expect(find.text('Status: Active'), findsOneWidget);
    await tester.tap(find.text('Family meeting'));
    await tester.pumpAndSettle();
    expect(find.text('Status: Active'), findsNWidgets(2));
  });

  testWidgets('attendance and request services can be supplied for UI tests', (
    tester,
  ) async {
    final state = await _createStudentState();
    addTearDown(state.dispose);
    final requestService = _RequestService();
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: StudentAttendancePage(
            attendanceService: _AttendanceService(),
            requestService: requestService,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No attendance records are available.'), findsOneWidget);
    await tester.tap(find.text('Apply Leave'));
    await tester.pumpAndSettle();
    expect(find.text('Apply for leave'), findsOneWidget);
    await tester.tap(find.text('From: Select date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('To: Select date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Family appointment');
    await tester.tap(find.text('Submit request'));
    await tester.pumpAndSettle();
    expect(requestService.requestType, 'Leave Request');
    expect(requestService.title, contains('Leave request'));
    expect(requestService.description, contains('Family appointment'));
  });

  test('student menu route remains student-role protected', () {
    expect(AppRouter.allowedRolesForRoute(AppRoutes.studentDashboardMenu), {
      'student',
    });
    expect(AppRouter.allowedRolesForRoute(AppRoutes.studentMenuStudentInfo), {
      'student',
    });
  });
}
