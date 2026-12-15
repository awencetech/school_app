import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:school_app/generated/l10n/app_localizations.dart';
import 'package:school_app/models/group.dart';
import 'package:school_app/routes/app_router.dart';
import 'package:school_app/routes/app_routes.dart';
import 'package:school_app/screens/admin/class_fileplan_page.dart';
import 'package:school_app/screens/admin/class_news_page.dart';
import 'package:school_app/screens/admin/class_planner_page.dart';
import 'package:school_app/screens/admin/class_resources_page.dart';
import 'package:school_app/screens/admin/class_timetable_page.dart';
import 'package:school_app/screens/admin/future_event_calendar_page.dart';
import 'package:school_app/screens/admin/group_messages_page.dart';
import 'package:school_app/screens/admin/homework_today_in_class_page.dart';
import 'package:school_app/screens/admin/online_assignment_page.dart';
import 'package:school_app/screens/staff/staff_write_message_page.dart';
import 'package:school_app/screens/student/student_group_info_page.dart';
import 'package:school_app/screens/student/student_more_options_screen.dart';
import 'package:school_app/services/app_state.dart';
import 'package:school_app/services/group_service.dart';
import 'package:school_app/services/student_service.dart';
import 'package:school_app/widgets/navigation/app_bottom_navigation.dart';

final _studentGroup = Group(
  id: 'student-class-42',
  name: 'Grade 10 C',
  code: '10-C',
  description: 'Grade 10 C - 2026-27',
  type: 'Main',
  status: 'Active',
  year: '2026',
);

class _StudentProfileService extends StudentService {
  @override
  Future<StudentRecord> getCurrentProfile({required String token}) async =>
      const StudentRecord(
        name: 'Student',
        className: 'Grade 10',
        section: 'C',
        studentId: 'student-100',
        admissionNumber: 'admission-100',
        parentName: '',
        mobileNumber: '',
        address: '',
        about: '',
        hobbies: '',
        role: 'student',
      );
}

class _StudentGroupService extends GroupService {
  _StudentGroupService(this.groups);

  final List<Group> groups;

  @override
  Future<List<Group>> getGroups({
    bool refresh = false,
    void Function(List<Group>)? onRefresh,
    String? typeFilter,
    String schoolId = 'default-school',
  }) async {
    expect(refresh, isTrue);
    return groups;
  }
}

class _RouteRecorder extends NavigatorObserver {
  RouteSettings? lastPushed;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    lastPushed = route.settings;
    super.didPush(route, previousRoute);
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

Widget _harness(
  AppState state, {
  Locale locale = const Locale('en'),
  List<Group>? groups,
  NavigatorObserver? observer,
}) => ChangeNotifierProvider<AppState>.value(
  value: state,
  child: MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: StudentMoreOptionsScreen(
      profileService: _StudentProfileService(),
      groupService: _StudentGroupService(groups ?? [_studentGroup]),
    ),
    navigatorObservers: [?observer],
    onGenerateRoute: AppRouter.onGenerateRoute,
  ),
);

Future<void> _withEmptyApi(Future<void> Function() action) =>
    http.runWithClient(
      action,
      () => MockClient(
        (_) async => http.Response(
          '[]',
          200,
          headers: const {'content-type': 'application/json'},
        ),
      ),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'all 14 tiles navigate to student features or explain blockers',
    (tester) => _withEmptyApi(() async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      AppRouter.markSplashShown();
      final state = await _createStudentState();
      addTearDown(state.dispose);
      final recorder = _RouteRecorder();
      await tester.pumpWidget(_harness(state, observer: recorder));
      await tester.pumpAndSettle();

      const options = <(String, String?, Type?)>[
        (
          'Group Info',
          AppRoutes.studentMoreOptionsGroupInfo,
          StudentGroupInfoPage,
        ),
        (
          'Future Event Calendar',
          AppRoutes.studentMoreOptionsFutureEvents,
          FutureEventCalendarPage,
        ),
        (
          'HW Today in class',
          AppRoutes.studentMoreOptionsHomework,
          HomeworkTodayInClassPage,
        ),
        (
          'Group Messages',
          AppRoutes.studentMoreOptionsGroupMessages,
          GroupMessagesPage,
        ),
        (
          'Write Message',
          AppRoutes.studentDashboardWriteMessage,
          StaffWriteMessagePage,
        ),
        ('Class Demography', null, null),
        (
          'Class Resources',
          AppRoutes.studentMoreOptionsClassResources,
          ClassResourcesPage,
        ),
        ('Photos News', AppRoutes.studentMoreOptionsPhotosNews, ClassNewsPage),
        (
          'Class TimeTable',
          AppRoutes.studentMoreOptionsClassTimetable,
          ClassTimetablePage,
        ),
        (
          'Class Planner',
          AppRoutes.studentMoreOptionsClassPlanner,
          ClassPlannerPage,
        ),
        ('Video Conf', null, null),
        (
          'Class FilePlan',
          AppRoutes.studentMoreOptionsClassFilePlan,
          ClassFileplanPage,
        ),
        (
          'Online Assignment',
          AppRoutes.studentMoreOptionsOnlineAssignment,
          OnlineAssignmentPage,
        ),
        ('Online Assessment', null, null),
      ];

      for (final (label, route, destination) in options) {
        final tile = find.text(label).first;
        await tester.ensureVisible(tile);
        await tester.tap(tile);
        await tester.pumpAndSettle();

        if (route == null) {
          expect(
            find.text(
              'This feature is not currently available for student accounts.',
            ),
            findsOneWidget,
            reason: label,
          );
          await tester.tap(find.text('OK'));
        } else {
          expect(recorder.lastPushed?.name, route, reason: label);
          expect(AppRouter.allowedRolesForRoute(route), {
            'student',
          }, reason: label);
          expect(find.byType(destination!), findsOneWidget, reason: label);
          expect(
            find.byType(AppBottomNavigation),
            findsOneWidget,
            reason: label,
          );
          expect(tester.takeException(), isNull, reason: '$label destination');
          if (route != AppRoutes.studentDashboardWriteMessage) {
            expect(
              identical(recorder.lastPushed?.arguments, _studentGroup),
              isTrue,
              reason: '$label must receive the authenticated student group',
            );
          }
          if (route == AppRoutes.studentMoreOptionsFutureEvents) {
            final calendar = tester.widget<FutureEventCalendarPage>(
              find.byType(FutureEventCalendarPage),
            );
            expect(calendar.studentGroupOnly, isTrue);
            expect(calendar.groupId, _studentGroup.id);
          }
          Navigator.of(tester.element(find.byType(destination))).pop();
        }
        await tester.pumpAndSettle();
      }
    }),
  );

  testWidgets('group-specific tiles explain when class membership is missing', (
    tester,
  ) async {
    AppRouter.markSplashShown();
    final state = await _createStudentState();
    addTearDown(state.dispose);
    await tester.pumpWidget(_harness(state, groups: const []));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Group Info'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Your assigned class could not be loaded. Group-specific features are unavailable until your class is available.',
      ),
      findsAtLeastNWidgets(1),
    );
  });

  testWidgets('unsupported state follows the selected app language', (
    tester,
  ) async {
    final state = await _createStudentState();
    addTearDown(state.dispose);
    const localizedMessages = <(Locale, String)>[
      (Locale('hi'), 'यह सुविधा फिलहाल छात्र खातों के लिए उपलब्ध नहीं है।'),
      (Locale('ta'), 'இந்த அம்சம் தற்போது மாணவர் கணக்குகளுக்கு கிடைக்கவில்லை.'),
    ];

    for (final (locale, message) in localizedMessages) {
      AppRouter.markSplashShown();
      await tester.pumpWidget(_harness(state, locale: locale));
      await tester.pumpAndSettle();
      final tile = find.text('Class Demography');
      await tester.ensureVisible(tile);
      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget);
      await tester.tap(find.byType(TextButton).last);
      await tester.pumpAndSettle();
    }
  });
}
