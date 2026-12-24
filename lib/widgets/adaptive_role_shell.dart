import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../generated/l10n/app_localizations.dart';
import '../models/news_item.dart';
import '../routes/app_router.dart';
import '../routes/app_routes.dart';
import '../services/app_route_observer.dart';
import '../services/app_state.dart';
import '../services/school_config_service.dart';
import '../services/user_menu_state.dart';
import '../theme/app_colors.dart';
import '../utils/safe_image_helper.dart';
import 'cards/important_news_marquee.dart';
import 'help_menu_screen.dart';
import 'logout_confirmation_dialog.dart';
import 'admin_bottom_nav.dart';
import 'user_action_menu.dart';
import '../screens/support/support_screen.dart';

class AdaptiveRoleShell extends StatefulWidget {
  const AdaptiveRoleShell({
    required this.child,
    required this.navigatorKey,
    super.key,
  });

  final Widget child;
  final GlobalKey<NavigatorState> navigatorKey;

  @override
  State<AdaptiveRoleShell> createState() => _AdaptiveRoleShellState();

  static List<_RoleNavigationItem> _navigationItems(
    String role,
    AppLocalizations localizations,
  ) {
    return switch (role) {
      'admin' => [
        _RoleNavigationItem(
          'Dashboard',
          kIsWeb ? Icons.dashboard : Icons.dashboard_outlined,
          AppRoutes.adminDashboard,
          matchDescendants: true,
          matchRoutes: [AppRoutes.adminHomeScreen],
        ),
        _RoleNavigationItem(
          'Students',
          kIsWeb ? Icons.school : Icons.school_outlined,
          AppRoutes.adminStudentOptions,
          matchDescendants: true,
          matchRoutes: [
            AppRoutes.adminListStudents,
            AppRoutes.adminStudentInfo,
            AppRoutes.adminStudentMenu,
            AppRoutes.adminAddStudent,
          ],
        ),
        _RoleNavigationItem(
          'Staff',
          kIsWeb ? Icons.people : Icons.people_outline,
          AppRoutes.adminStaffOptions,
          matchDescendants: true,
          matchRoutes: [
            AppRoutes.adminListTeachers,
            AppRoutes.adminEmployeeInfo,
            AppRoutes.adminStaffAccess,
            AppRoutes.adminOtherStaffResource,
            AppRoutes.adminOtherStaffResourceHistory,
            AppRoutes.adminAddStaff,
            AppRoutes.adminAddAdmin,
          ],
        ),
        _RoleNavigationItem(
          'Classes & groups',
          kIsWeb ? Icons.class_ : Icons.class_outlined,
          AppRoutes.adminOtherGroups,
          matchDescendants: true,
          matchRoutes: [
            AppRoutes.adminListClasses,
            AppRoutes.adminOtherGroups,
            AppRoutes.adminOtherGroupDetails,
            AppRoutes.adminGroupDetails,
            AppRoutes.adminSection,
            AppRoutes.adminAddGroup,
            AppRoutes.adminAddClasses,
            AppRoutes.adminQuickGroupClass,
            AppRoutes.teacherGroupClasses,
          ],
        ),
        _RoleNavigationItem(
          'Attendance & leave',
          kIsWeb ? Icons.event_available : Icons.event_available_outlined,
          AppRoutes.adminEmployeeAttendance,
          matchRoutes: [
            AppRoutes.adminEmpLeaveApproval,
            AppRoutes.adminGateRegister,
            AppRoutes.adminTrackBusGps,
            AppRoutes.adminOneOnOne,
            AppRoutes.adminQuickCheckApproval,
            AppRoutes.adminQuickRequest,
            AppRoutes.adminQuickGroupsClassBus,
            AppRoutes.adminQuickTrackUniRoute,
            AppRoutes.adminQuickTrackSp,
            AppRoutes.adminQuickTrack,
            AppRoutes.teacherTakeAttendance,
            AppRoutes.teacherLeaveApproval,
            AppRoutes.teacherOneOnOneMeeting,
            AppRoutes.teacherPickDropEntry,
          ],
          matchDescendants: true,
        ),
        _RoleNavigationItem(
          'School information',
          kIsWeb ? Icons.event_note : Icons.event_note_outlined,
          AppRoutes.adminKnowYourSchool,
          matchDescendants: true,
          matchRoutes: [
            AppRoutes.adminDashboardNewsletter,
            AppRoutes.adminSchoolNews,
            AppRoutes.adminQuickCalendar,
            AppRoutes.adminQuickPtm,
            AppRoutes.teacherFutureEventCalendar,
            AppRoutes.adminKnowYourSchoolWebsiteEdit,
            AppRoutes.adminKnowYourSchoolSchoolHandbookEdit,
            AppRoutes.adminKnowYourSchoolEventsCelebrationEdit,
            AppRoutes.adminKnowYourSchoolSchoolResourcesEdit,
            AppRoutes.adminKnowYourSchoolNewsletterEdit,
            AppRoutes.adminKnowYourSchoolAnnouncementEdit,
            AppRoutes.adminKnowYourSchoolDemographyEdit,
            AppRoutes.adminKnowYourSchoolFacebookEdit,
            AppRoutes.adminKnowYourSchoolYoutubeEdit,
            AppRoutes.adminKnowYourSchoolWhatsappEdit,
            AppRoutes.adminKnowYourSchoolInstagramEdit,
            AppRoutes.adminKnowYourSchoolLibraryEdit,
          ],
        ),
        _RoleNavigationItem(
          'Reports',
          kIsWeb ? Icons.assessment : Icons.assessment_outlined,
          AppRoutes.adminQuickDashboardSummary,
          matchDescendants: true,
          matchRoutes: [
            AppRoutes.adminDashboardDemography,
            AppRoutes.adminMedicalEventList,
            AppRoutes.teacherGroupDashboard,
            AppRoutes.teacherHappinessReport,
            AppRoutes.teacherClassFeeDetails,
            AppRoutes.teacherDiarySummary,
            AppRoutes.teacherMedicalEventList,
            AppRoutes.teacherAppreciateAward,
          ],
        ),
        _RoleNavigationItem(
          'School settings',
          kIsWeb ? Icons.settings : Icons.settings_outlined,
          AppRoutes.adminMainEdit,
          matchDescendants: true,
          matchRoutes: [
            AppRoutes.adminMainEditSplashScreen,
            AppRoutes.adminMainEditSchoolSettings,
            AppRoutes.adminMainEditSchoolContent,
            AppRoutes.adminMainEditGradePage,
            AppRoutes.adminMainEditContentEdit,
            AppRoutes.adminDashboardLibrary,
            AppRoutes.adminChangePassword,
          ],
        ),
        _RoleNavigationItem(
          localizations.messages,
          kIsWeb ? Icons.mail : Icons.mail_outline,
          AppRoutes.adminQuickMessages,
          matchDescendants: true,
          matchRoutes: [
            AppRoutes.adminQuickWriteMessage,
            AppRoutes.adminWrite,
            AppRoutes.teacherGroupMessages,
            AppRoutes.teacherWriteMessage,
            AppRoutes.teacherEditGroupMessages,
            AppRoutes.teacherEditWriteMessage,
          ],
        ),
        _RoleNavigationItem(
          'Other options',
          kIsWeb ? Icons.grid_view : Icons.grid_view_outlined,
          AppRoutes.adminOtherOptions,
          matchRoutes: [AppRoutes.adminAdd, AppRoutes.adminQuickAccess],
          matchDescendants: true,
        ),
        _RoleNavigationItem(
          'Profile',
          kIsWeb ? Icons.account_circle : Icons.account_circle_outlined,
          AppRoutes.adminUserProfile,
          matchDescendants: true,
        ),
        _RoleNavigationItem(
          localizations.support,
          kIsWeb ? Icons.help : Icons.help_outline,
          AppRoutes.supportQuery,
          matchDescendants: true,
          matchRoutes: [AppRoutes.privacyPolicy],
        ),
      ],
      'staff' => [
        _RoleNavigationItem(
          localizations.dashboard,
          Icons.dashboard_outlined,
          AppRoutes.staffDashboard,
        ),
        _RoleNavigationItem(
          'Staff information',
          Icons.person_outline,
          AppRoutes.staffInfo,
        ),
        _RoleNavigationItem(
          'Apply leave',
          Icons.event_note_outlined,
          AppRoutes.staffApplyLeave,
        ),
        _RoleNavigationItem(
          'Events calendar',
          Icons.calendar_month_outlined,
          AppRoutes.staffEventCalendar,
        ),
        _RoleNavigationItem(
          'Resources',
          Icons.folder_open_outlined,
          AppRoutes.staffResources,
        ),
        _RoleNavigationItem(
          localizations.messages,
          Icons.chat_bubble_outline,
          AppRoutes.staffDashboardMessages,
        ),
        _RoleNavigationItem(
          localizations.support,
          Icons.help_outline,
          AppRoutes.supportQuery,
        ),
      ],
      'student' => [
        _RoleNavigationItem(
          localizations.dashboard,
          Icons.dashboard_outlined,
          AppRoutes.studentDashboard,
        ),
        _RoleNavigationItem(
          'Student menu',
          Icons.grid_view_outlined,
          AppRoutes.studentDashboardMenu,
        ),
        _RoleNavigationItem(
          'Student information',
          Icons.person_outline,
          AppRoutes.studentDashboardInfo,
        ),
        _RoleNavigationItem(
          'Attendance',
          Icons.event_available_outlined,
          AppRoutes.studentDashboardAttendance,
        ),
        _RoleNavigationItem(
          'Resources',
          Icons.folder_open_outlined,
          AppRoutes.studentMenuStudentResources,
        ),
        _RoleNavigationItem(
          localizations.messages,
          Icons.chat_bubble_outline,
          AppRoutes.studentDashboardMessages,
        ),
        _RoleNavigationItem(
          localizations.support,
          Icons.help_outline,
          AppRoutes.supportQuery,
        ),
      ],
      _ => const [],
    };
  }

  static int _selectedIndex(
    List<_RoleNavigationItem> items,
    String? routeName,
  ) {
    if (routeName == null) return 0;
    var selectedIndex = 0;
    var longestMatch = -1;
    for (var index = 0; index < items.length; index++) {
      final item = items[index];
      final routes = [item.route, ...item.matchRoutes];
      for (final route in routes) {
        final matches =
            routeName == route ||
            (route.endsWith('/')
                    ? routeName.startsWith(route)
                    : routeName.startsWith('$route/')) &&
                (route != item.route || item.matchDescendants);
        if (matches && route.length > longestMatch) {
          longestMatch = route.length;
          selectedIndex = index;
        }
      }
    }
    return selectedIndex;
  }

  static const Map<String, String> _adminRouteTitles = {
    AppRoutes.adminDashboard: 'Admin dashboard',
    AppRoutes.adminQuickAccess: 'Quick access',
    AppRoutes.adminQuickMessages: 'Messages',
    AppRoutes.adminQuickCalendar: 'Events calendar',
    AppRoutes.adminQuickDashboardSummary: 'Dashboard summary',
    AppRoutes.adminQuickWriteMessage: 'Write message',
    AppRoutes.adminQuickRequest: 'Requests',
    AppRoutes.adminQuickGroupClass: 'Group class',
    AppRoutes.adminQuickPtm: 'PTM',
    AppRoutes.adminQuickGroupsClassBus: 'Groups and class buses',
    AppRoutes.adminQuickCheckApproval: 'Request approvals',
    AppRoutes.adminQuickTrackUniRoute: 'Track UNI route',
    AppRoutes.adminQuickTrackSp: 'Track SP route',
    AppRoutes.adminQuickTrack: 'Track route',
    AppRoutes.adminMedicalEventList: 'Medical events',
    AppRoutes.adminMedicalEventListView: 'Medical event details',
    AppRoutes.adminDashboardNewsletter: 'School newsletter',
    AppRoutes.adminDashboardDemography: 'Class demography',
    AppRoutes.adminDashboardLibrary: 'Library',
    AppRoutes.adminSchoolNews: 'School news',
    AppRoutes.adminOtherOptions: 'Other options',
    AppRoutes.adminOtherStaffResource: 'Staff resources',
    AppRoutes.adminStaffAccess: 'Staff access',
    AppRoutes.adminStaffAccessEdit: 'Edit staff access',
    AppRoutes.adminOtherStaffResourceHistory: 'Staff resource history',
    AppRoutes.adminOtherStaffResourceHistoryView: 'Staff resource image',
    AppRoutes.adminWrite: 'Write message',
    AppRoutes.adminTrackBusGps: 'Track bus',
    AppRoutes.adminEmployeeAttendance: 'Employee attendance',
    AppRoutes.adminEmpLeaveApproval: 'Leave approvals',
    AppRoutes.adminEmpLeaveApprovalHistory: 'Leave history',
    AppRoutes.adminOneOnOne: 'Staff meetings',
    AppRoutes.adminOneOnOneMeetingInfo: 'Meeting history',
    AppRoutes.adminGateRegister: 'Gate register',
    AppRoutes.adminMainEdit: 'School content',
    AppRoutes.adminAdd: 'Add records',
    AppRoutes.adminKnowYourSchool: 'Know your school',
    AppRoutes.adminKnowYourSchoolWebsiteEdit: 'School website',
    AppRoutes.adminKnowYourSchoolSchoolHandbookEdit: 'School handbook',
    AppRoutes.adminKnowYourSchoolEventsCelebrationEdit:
        'Events and celebrations',
    AppRoutes.adminKnowYourSchoolEventsCelebrationEditAddEvent: 'Add event',
    AppRoutes.adminKnowYourSchoolEventsCelebrationEditEditEvent: 'Edit event',
    AppRoutes.adminKnowYourSchoolSchoolResourcesEdit: 'School resources',
    AppRoutes.adminKnowYourSchoolNewsletterEdit: 'Edit newsletter',
    AppRoutes.adminKnowYourSchoolAnnouncementEdit: 'Announcements',
    AppRoutes.adminKnowYourSchoolDemographyEdit: 'Edit demography',
    AppRoutes.adminKnowYourSchoolFacebookEdit: 'Facebook settings',
    AppRoutes.adminKnowYourSchoolYoutubeEdit: 'YouTube settings',
    AppRoutes.adminKnowYourSchoolWhatsappEdit: 'WhatsApp settings',
    AppRoutes.adminKnowYourSchoolInstagramEdit: 'Instagram settings',
    AppRoutes.adminKnowYourSchoolLibraryEdit: 'Library settings',
    AppRoutes.adminStudentOptions: 'Student management',
    AppRoutes.adminListStudents: 'Student list',
    AppRoutes.adminStudentInfo: 'Student information',
    AppRoutes.adminStudentMenu: 'Student menu',
    AppRoutes.adminStaffOptions: 'Staff management',
    AppRoutes.adminListClasses: 'Classes and sections',
    AppRoutes.adminListTeachers: 'Staff list',
    AppRoutes.adminEmployeeInfo: 'Staff details',
    AppRoutes.adminMainEditSplashScreen: 'Splash screen settings',
    AppRoutes.adminMainEditSchoolSettings: 'School settings',
    AppRoutes.adminMainEditSchoolContent: 'School content management',
    AppRoutes.adminMainEditGradePage: 'Grade content',
    AppRoutes.adminMainEditContentEdit: 'Edit content',
    AppRoutes.adminAddStudent: 'Add student',
    AppRoutes.adminAddStaff: 'Add staff',
    AppRoutes.adminAddAdmin: 'Add administrator',
    AppRoutes.adminAddGroup: 'Create group',
    AppRoutes.adminAddClasses: 'Create class',
    AppRoutes.adminOtherGroups: 'Classes and groups',
    AppRoutes.adminOtherGroupDetails: 'Group details',
    AppRoutes.adminGroupDetails: 'Group details',
    AppRoutes.adminHomeScreen: 'Admin home',
    AppRoutes.adminSection: 'Sections',
    AppRoutes.teacherGroupClasses: 'Class menu',
    AppRoutes.teacherGroupClassMenu: 'Group menu',
    AppRoutes.teacherGroupInfo: 'Group information',
    AppRoutes.teacherFutureEventCalendar: 'Class events',
    AppRoutes.teacherHomeworkToday: 'Homework',
    AppRoutes.teacherGroupMessages: 'Group messages',
    AppRoutes.teacherWriteMessage: 'Write group message',
    AppRoutes.teacherClassDemography: 'Class demography',
    AppRoutes.teacherClassResources: 'Class resources',
    AppRoutes.teacherPhotosNews: 'Class news',
    AppRoutes.teacherClassTimetable: 'Class timetable',
    AppRoutes.teacherClassTimetableAdd: 'Edit timetable',
    AppRoutes.teacherClassPlanner: 'Class planner',
    AppRoutes.teacherVideoConference: 'Online class',
    AppRoutes.teacherClassFilePlan: 'Class file plan',
    AppRoutes.teacherOnlineAssignment: 'Assignments',
    AppRoutes.teacherOnlineAssessment: 'Assessments',
    AppRoutes.teacherGroupInfoEdit: 'Edit group information',
    AppRoutes.teacherEditFutureEventCalendar: 'Edit class events',
    AppRoutes.teacherEditHomeworkToday: 'Edit homework',
    AppRoutes.teacherHomeworkAdd: 'Add homework',
    AppRoutes.teacherTodayClassAdd: 'Add class update',
    AppRoutes.teacherEditGroupMessages: 'Edit group messages',
    AppRoutes.teacherEditWriteMessage: 'Edit group message',
    AppRoutes.teacherEditClassDemography: 'Edit class demography',
    AppRoutes.teacherEditClassResources: 'Edit class resources',
    AppRoutes.teacherEditPhotosNews: 'Edit class news',
    AppRoutes.teacherEditClassTimetable: 'Edit timetable',
    AppRoutes.teacherEditClassPlanner: 'Edit class planner',
    AppRoutes.teacherEditVideoConference: 'Edit online class',
    AppRoutes.teacherEditClassFilePlan: 'Edit class file plan',
    AppRoutes.teacherEditOnlineAssignment: 'Edit assignment',
    AppRoutes.teacherEditOnlineAssessment: 'Edit assessment',
    AppRoutes.teacherGroupDashboard: 'Group dashboard',
    AppRoutes.teacherDiarySummary: 'Diary summary',
    AppRoutes.teacherTakeAttendance: 'Class attendance',
    AppRoutes.teacherAppreciateAward: 'Achievements',
    AppRoutes.teacherLeaveApproval: 'Leave approvals',
    AppRoutes.teacherMedicalEventList: 'Medical events',
    AppRoutes.teacherHappinessReport: 'Happiness report',
    AppRoutes.teacherOneOnOneMeeting: 'One-on-one meetings',
    AppRoutes.teacherPickDropEntry: 'Pick-up and drop-off',
    AppRoutes.teacherAccessManagement: 'Access management',
    AppRoutes.teacherClassFeeDetails: 'Class fee report',
  };

  static String _adminPageTitle(String? routeName) {
    if (routeName == null || routeName.isEmpty) return 'Admin dashboard';

    if (routeName.contains('/group-menu/')) {
      return _titleCaseRoutePart(routeName.split('/').last);
    }
    if (routeName.startsWith('${AppRoutes.adminEmployeeAttendance}/')) {
      return 'Attendance history';
    }
    if (routeName.startsWith('${AppRoutes.adminStaffAccessEdit}/')) {
      return 'Edit staff access';
    }
    if (routeName.startsWith(AppRoutes.adminOtherGroupDetails)) {
      return 'Group details';
    }

    final exactTitle = _adminRouteTitles[routeName];
    if (exactTitle != null) return exactTitle;

    var bestRoute = '';
    var bestTitle = '';
    for (final entry in _adminRouteTitles.entries) {
      final route = entry.key;
      if (route == AppRoutes.adminDashboard ||
          route == AppRoutes.adminOtherOptions ||
          route == AppRoutes.adminAdd ||
          route == AppRoutes.adminQuickAccess) {
        continue;
      }
      final isPrefix = route.endsWith('/')
          ? routeName.startsWith(route)
          : routeName.startsWith('$route/');
      if (isPrefix && route.length > bestRoute.length) {
        bestRoute = route;
        bestTitle = entry.value;
      }
    }
    if (bestTitle.isNotEmpty) return bestTitle;

    return _titleCaseRoutePart(routeName.split('/').last);
  }

  static String _titleCaseRoutePart(String value) {
    return value
        .split(RegExp(r'[-_]'))
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }

  static bool _usesAdminShellTopBar(
    String? routeName, {
    required bool desktop,
  }) {
    if (routeName == null) return false;
    const desktopPageHeaderRoutes = {
      AppRoutes.adminDashboard,
      AppRoutes.adminOtherOptions,
      AppRoutes.adminStudentOptions,
      AppRoutes.adminStaffOptions,
      AppRoutes.adminListStudents,
      AppRoutes.adminListTeachers,
      AppRoutes.adminEmployeeAttendance,
      AppRoutes.adminAddAdmin,
    };
    if (desktopPageHeaderRoutes.contains(routeName)) return desktop;

    const appBarlessRoutes = {
      AppRoutes.adminKnowYourSchoolWebsiteEdit,
      AppRoutes.adminKnowYourSchoolSchoolHandbookEdit,
      AppRoutes.adminKnowYourSchoolSchoolResourcesEdit,
      AppRoutes.adminKnowYourSchoolNewsletterEdit,
      AppRoutes.adminKnowYourSchoolDemographyEdit,
      AppRoutes.adminKnowYourSchoolFacebookEdit,
      AppRoutes.adminKnowYourSchoolYoutubeEdit,
      AppRoutes.adminKnowYourSchoolWhatsappEdit,
      AppRoutes.adminKnowYourSchoolInstagramEdit,
      AppRoutes.adminKnowYourSchoolLibraryEdit,
    };
    return appBarlessRoutes.contains(routeName);
  }

  static String _profileRoute(String role) => switch (role) {
    'admin' => AppRoutes.adminUserProfile,
    'staff' => AppRoutes.staffInfo,
    _ => AppRoutes.studentDashboardInfo,
  };

  static String _messagesRoute(String role) => switch (role) {
    'admin' => AppRoutes.adminQuickMessages,
    'staff' => AppRoutes.staffDashboardMessages,
    _ => AppRoutes.studentDashboardMessages,
  };
}

class _AdaptiveRoleShellState extends State<AdaptiveRoleShell> {
  bool _sidebarCollapsed = false;
  int _adminFooterIndex = 0;

  @override
  void initState() {
    super.initState();
    appRouteObserver.currentRouteName.addListener(_handleRouteChanged);
  }

  void _handleRouteChanged() {
    if (_adminFooterIndex != 0 && mounted) {
      setState(() => _adminFooterIndex = 0);
    }
  }

  void _confirmLogout(BuildContext context) {
    final userMenuState = context.read<UserMenuState>();
    confirmAndLogout(
      context,
      onBeforeLogout: () {
        if (!mounted) return;
        if (_adminFooterIndex != 0) {
          setState(() => _adminFooterIndex = 0);
        }
        userMenuState.close();
      },
    );
  }

  @override
  void dispose() {
    appRouteObserver.currentRouteName.removeListener(_handleRouteChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (!kIsWeb || constraints.maxWidth < 768) return widget.child;

        return ValueListenableBuilder<String?>(
          valueListenable: appRouteObserver.currentRouteName,
          child: widget.child,
          builder: (context, routeName, navigator) {
            // The public landing shell owns its full-width layout and bottom
            // navigation. Keep it out of the authenticated role/sidebar shell
            // even when an existing session is restored on the web.
            const publicRoutes = {
              AppRoutes.main,
              AppRoutes.language,
              AppRoutes.splash,
              AppRoutes.supportQuery,
              AppRoutes.privacyPolicy,
            };
            if (publicRoutes.contains(routeName) ||
                appRouteObserver.containsRoute(AppRoutes.main)) {
              return navigator!;
            }

            final appState = context.watch<AppState>();
            final role = AppState.normalizeSupportedRole(
              appState.currentUserRole,
            );
            final allowedRoles = AppRouter.allowedRolesForRoute(routeName);
            final isSupportRoute =
                routeName == AppRoutes.supportQuery ||
                routeName == AppRoutes.privacyPolicy;
            if (!appState.isInitialized ||
                !appState.isLoggedIn ||
                role == null ||
                (!isSupportRoute &&
                    (allowedRoles == null || !allowedRoles.contains(role)))) {
              return navigator!;
            }

            final roleDashboardRoute =
                (role == 'admin' && routeName == AppRoutes.adminDashboard) ||
                (role == 'staff' && routeName == AppRoutes.staffDashboard) ||
                (role == 'student' && routeName == AppRoutes.studentDashboard);
            if (roleDashboardRoute && constraints.maxWidth >= 1100) {
              return RoleDesktopMode(
                enabled: true,
                desktop: true,
                child: SizedBox.expand(child: navigator!),
              );
            }

            final sidebarWidth = role == 'admin'
                ? constraints.maxWidth *
                      (constraints.maxWidth >= 1100
                          ? 0.32
                          : routeName == AppRoutes.adminDashboard
                          ? 0.32
                          : 0.33)
                : _sidebarCollapsed
                ? 76.0
                : 256.0;
            final localizations = AppLocalizations.of(context);
            final items = AdaptiveRoleShell._navigationItems(
              role,
              localizations,
            );
            final selectedIndex = AdaptiveRoleShell._selectedIndex(
              items,
              routeName,
            );
            final profileRoute = AdaptiveRoleShell._profileRoute(role);
            final messagesRoute = AdaptiveRoleShell._messagesRoute(role);

            if (role == 'admin' && constraints.maxWidth >= 1100) {
              final userMenuState = context.watch<UserMenuState>();
              final userName =
                  (appState.currentUserEmail ??
                          appState.currentUserId ??
                          'Administrator')
                      .trim();
              return Scaffold(
                key: const ValueKey('admin-desktop-shell'),
                backgroundColor: AppColors.background,
                body: Column(
                  children: [
                    _AdminDesktopHeader(
                      userName: userName,
                      onProfile: () => widget.navigatorKey.currentState
                          ?.pushNamed(profileRoute),
                    ),
                    Expanded(
                      child: Stack(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _RoleSidebar(
                                role: role,
                                isDashboard: true,
                                width: sidebarWidth,
                                currentRouteName: routeName,
                                showLogout: false,
                                items: items,
                                selectedIndex: selectedIndex,
                                onSelected: (item) {
                                  context.read<UserMenuState>().close();
                                  if (_adminFooterIndex != 0) {
                                    setState(() => _adminFooterIndex = 0);
                                  }
                                  final currentNavigator =
                                      widget.navigatorKey.currentState;
                                  if (currentNavigator == null) {
                                    throw StateError(
                                      'The app navigator is unavailable.',
                                    );
                                  }
                                  if (item.route == AppRoutes.adminDashboard) {
                                    if (appRouteObserver.containsRoute(
                                      item.route,
                                    )) {
                                      currentNavigator.popUntil(
                                        (route) =>
                                            route.settings.name == item.route,
                                      );
                                    } else {
                                      currentNavigator.pushNamed<void>(
                                        item.route,
                                      );
                                    }
                                    return;
                                  }
                                  if (item.route != routeName) {
                                    currentNavigator.pushNamed<void>(
                                      item.route,
                                    );
                                  }
                                },
                                onLogout: () {
                                  final navigatorContext =
                                      widget.navigatorKey.currentContext;
                                  if (navigatorContext != null) {
                                    _confirmLogout(navigatorContext);
                                  }
                                },
                              ),
                              const SizedBox(
                                width: 1,
                                child: ColoredBox(color: Color(0xFF667085)),
                              ),
                              Expanded(
                                child: ColoredBox(
                                  color: AppColors.background,
                                  child: RoleDesktopMode(
                                    enabled: true,
                                    desktop: true,
                                    child: SizedBox.expand(
                                      child: switch (_adminFooterIndex) {
                                        2 => const HelpMenuScreen(),
                                        3 => const SupportScreen(),
                                        _ => navigator!,
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (userMenuState.isOpen)
                            Positioned.fill(
                              child: GestureDetector(
                                onTap: userMenuState.close,
                                child: const ColoredBox(
                                  color: Colors.transparent,
                                ),
                              ),
                            ),
                          if (userMenuState.isOpen)
                            UserActionMenu(
                              onProfileTap: () {
                                userMenuState.close();
                                widget.navigatorKey.currentState?.pushNamed(
                                  profileRoute,
                                );
                              },
                              onPasswordTap: () {
                                userMenuState.close();
                                widget.navigatorKey.currentState?.pushNamed(
                                  AppRoutes.adminChangePassword,
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                    _AdminDesktopFooter(
                      currentIndex: _adminFooterIndex,
                      onBeforeLogout: () {
                        if (_adminFooterIndex != 0) {
                          setState(() => _adminFooterIndex = 0);
                        }
                        userMenuState.close();
                      },
                      onItemSelected: (index) {
                        setState(() => _adminFooterIndex = index);
                        if (index == 0) {
                          final currentNavigator =
                              widget.navigatorKey.currentState;
                          if (currentNavigator != null) {
                            if (appRouteObserver.containsRoute(
                              AppRoutes.adminDashboard,
                            )) {
                              currentNavigator.popUntil(
                                (route) =>
                                    route.settings.name ==
                                    AppRoutes.adminDashboard,
                              );
                            } else {
                              currentNavigator.pushNamed<void>(
                                AppRoutes.adminDashboard,
                              );
                            }
                          }
                        }
                      },
                    ),
                  ],
                ),
              );
            }

            return Scaffold(
              backgroundColor: AppColors.background,
              body: Row(
                children: [
                  _RoleSidebar(
                    role: role,
                    isDashboard:
                        role == 'admin' &&
                        routeName == AppRoutes.adminDashboard,
                    width: sidebarWidth,
                    currentRouteName: routeName,
                    items: items,
                    selectedIndex: selectedIndex,
                    onSelected: (item) {
                      final navigator = widget.navigatorKey.currentState;
                      if (navigator == null) {
                        throw StateError('The app navigator is unavailable.');
                      }

                      if (role == 'admin' &&
                          item.route == AppRoutes.adminDashboard) {
                        if (appRouteObserver.containsRoute(item.route)) {
                          navigator.popUntil(
                            (route) => route.settings.name == item.route,
                          );
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (navigator.mounted &&
                                appRouteObserver.currentRouteName.value !=
                                    item.route) {
                              navigator.pushNamed<void>(item.route);
                            }
                          });
                        } else {
                          navigator.pushNamed<void>(item.route);
                        }
                        return;
                      }

                      if (item.route == routeName) return;
                      navigator.pushNamed(item.route);
                    },
                    onLogout: () {
                      final navigatorContext =
                          widget.navigatorKey.currentContext;
                      if (navigatorContext != null) {
                        _confirmLogout(navigatorContext);
                      }
                    },
                  ),
                  const SizedBox(
                    width: 1,
                    child: ColoredBox(color: Color(0xFF667085)),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (role != 'admin' ||
                            AdaptiveRoleShell._usesAdminShellTopBar(
                              routeName,
                              desktop:
                                  role == 'admin' ||
                                  constraints.maxWidth >= 1024,
                            ))
                          _RoleTopBar(
                            pageTitle: role == 'admin'
                                ? AdaptiveRoleShell._adminPageTitle(routeName)
                                : items.isEmpty
                                ? '${role[0].toUpperCase()}${role.substring(1)} portal'
                                : items[selectedIndex].label,
                            onToggleSidebar:
                                role != 'admin' && constraints.maxWidth >= 1024
                                ? () => setState(
                                    () =>
                                        _sidebarCollapsed = !_sidebarCollapsed,
                                  )
                                : null,
                            sidebarCollapsed: _sidebarCollapsed,
                            onNotifications: () => widget
                                .navigatorKey
                                .currentState
                                ?.pushNamed(messagesRoute),
                            onProfile: () => widget.navigatorKey.currentState
                                ?.pushNamed(profileRoute),
                            userId: appState.currentUserId ?? '',
                            isAdmin: role == 'admin',
                            schoolName: roleDashboardRoute
                                ? context
                                      .watch<SchoolConfigService>()
                                      .schoolName
                                : null,
                            isDashboard:
                                role == 'admin' &&
                                routeName == AppRoutes.adminDashboard,
                          ),
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, contentConstraints) {
                              final availableWidth =
                                  contentConstraints.maxWidth.isFinite
                                  ? contentConstraints.maxWidth
                                  : constraints.maxWidth - sidebarWidth;
                              final availableHeight =
                                  contentConstraints.maxHeight.isFinite
                                  ? contentConstraints.maxHeight
                                  : constraints.maxHeight;
                              final contentWidth =
                                  role == 'admin' || availableWidth <= 1440
                                  ? availableWidth
                                  : 1440.0;
                              return Center(
                                child: SizedBox(
                                  width: contentWidth,
                                  height: availableHeight,
                                  child: RoleDesktopMode(
                                    enabled: true,
                                    desktop:
                                        role == 'admin' ||
                                        (constraints.maxWidth >= 1024 &&
                                            !roleDashboardRoute),
                                    child: MediaQuery(
                                      data: MediaQuery.of(context).copyWith(
                                        size: Size(
                                          contentWidth,
                                          availableHeight,
                                        ),
                                      ),
                                      child: Theme(
                                        data: role == 'admin'
                                            ? Theme.of(context).copyWith(
                                                iconTheme: const IconThemeData(
                                                  size: 20,
                                                  color:
                                                      AppColors.secondaryText,
                                                ),
                                                iconButtonTheme:
                                                    const IconButtonThemeData(
                                                      style: ButtonStyle(
                                                        minimumSize:
                                                            WidgetStatePropertyAll(
                                                              Size(40, 40),
                                                            ),
                                                        maximumSize:
                                                            WidgetStatePropertyAll(
                                                              Size(40, 40),
                                                            ),
                                                        tapTargetSize:
                                                            MaterialTapTargetSize
                                                                .shrinkWrap,
                                                        iconSize:
                                                            WidgetStatePropertyAll(
                                                              20,
                                                            ),
                                                      ),
                                                    ),
                                              )
                                            : Theme.of(context),
                                        child: SizedBox.expand(
                                          child: navigator!,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class RoleDesktopMode extends InheritedWidget {
  const RoleDesktopMode({
    required this.enabled,
    required this.desktop,
    required super.child,
    super.key,
  });

  final bool enabled;
  final bool desktop;

  static bool isEnabled(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RoleDesktopMode>()?.enabled ??
      false;

  static bool isDesktop(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RoleDesktopMode>()?.desktop ??
      false;

  @override
  bool updateShouldNotify(RoleDesktopMode oldWidget) =>
      enabled != oldWidget.enabled || desktop != oldWidget.desktop;
}

class _RoleNavigationItem {
  const _RoleNavigationItem(
    this.label,
    this.icon,
    this.route, {
    this.matchDescendants = false,
    this.matchRoutes = const [],
  });

  final String label;
  final IconData icon;
  final String route;
  final bool matchDescendants;
  final List<String> matchRoutes;
}

class _RoleSidebar extends StatelessWidget {
  const _RoleSidebar({
    required this.role,
    required this.isDashboard,
    required this.width,
    this.currentRouteName,
    this.showLogout = true,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    required this.onLogout,
  });

  final String role;
  final bool isDashboard;
  final double width;
  final String? currentRouteName;
  final bool showLogout;
  final List<_RoleNavigationItem> items;
  final int selectedIndex;
  final ValueChanged<_RoleNavigationItem> onSelected;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final compact = width < 120;
    if (role == 'admin') {
      return _AdminWorkspacePanel(
        width: width,
        isDashboard: isDashboard,
        currentRouteName: currentRouteName,
        showLogout: showLogout,
        items: items,
        selectedIndex: selectedIndex,
        onSelected: onSelected,
        onLogout: onLogout,
      );
    }
    return Material(
      color: AppColors.primary,
      child: SizedBox(
        width: width,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 8 : 20,
                  vertical: 22,
                ),
                child: Row(
                  mainAxisAlignment: compact
                      ? MainAxisAlignment.center
                      : MainAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.school_outlined,
                      color: Colors.white,
                      size: 28,
                    ),
                    if (!compact) ...[
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'MMHSS',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (!compact)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${role[0].toUpperCase()}${role.substring(1)} workspace',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              const Divider(color: Color(0x33FFFFFF), height: 1),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 8 : 12,
                    vertical: 16,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final selected = index == selectedIndex;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Tooltip(
                        message: compact ? item.label : '',
                        child: Material(
                          color: selected
                              ? Colors.white.withValues(alpha: 0.14)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => onSelected(item),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: compact ? 0 : 14,
                                vertical: 12,
                              ),
                              child: Row(
                                mainAxisAlignment: compact
                                    ? MainAxisAlignment.center
                                    : MainAxisAlignment.start,
                                children: [
                                  Icon(
                                    item.icon,
                                    size: 20,
                                    color: selected
                                        ? Colors.white
                                        : Colors.white.withValues(alpha: 0.78),
                                  ),
                                  if (!compact) ...[
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Text(
                                        item.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Colors.white.withValues(
                                            alpha: selected ? 1 : 0.82,
                                          ),
                                          fontSize: 14,
                                          fontWeight: selected
                                              ? FontWeight.w600
                                              : FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const Divider(color: Color(0x33FFFFFF), height: 1),
              Padding(
                padding: EdgeInsets.all(compact ? 8 : 12),
                child: Tooltip(
                  message: compact ? AppLocalizations.of(context).logout : '',
                  child: TextButton.icon(
                    onPressed: onLogout,
                    icon: const Icon(
                      Icons.logout,
                      color: Colors.white,
                      size: 20,
                    ),
                    label: compact
                        ? const SizedBox.shrink()
                        : Text(
                            AppLocalizations.of(context).logout,
                            style: const TextStyle(color: Colors.white),
                          ),
                    style: TextButton.styleFrom(
                      minimumSize: Size(width - (compact ? 16 : 24), 46),
                      alignment: compact
                          ? Alignment.center
                          : Alignment.centerLeft,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminWorkspacePanel extends StatelessWidget {
  const _AdminWorkspacePanel({
    required this.width,
    required this.isDashboard,
    this.currentRouteName,
    this.showLogout = true,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    required this.onLogout,
  });

  final double width;
  final bool isDashboard;
  final String? currentRouteName;
  final bool showLogout;
  final List<_RoleNavigationItem> items;
  final int selectedIndex;
  final ValueChanged<_RoleNavigationItem> onSelected;
  final VoidCallback onLogout;

  static const _iconColors = <Color>[
    Color(0xFF4F83CC),
    Color(0xFF16A085),
    Color(0xFFEB7A2D),
    Color(0xFF8E5CC7),
    Color(0xFFE05252),
    Color(0xFF2FA8A2),
    Color(0xFFF2A43A),
    Color(0xFF5579C6),
    Color(0xFFDD6A8B),
    Color(0xFF6C9B46),
    Color(0xFF6A78A8),
    Color(0xFF8B67A8),
  ];

  static const _mobileTileColors = <String, Color>{
    AppRoutes.adminDashboard: Color(0xFF1E4D8F),
    AppRoutes.adminStudentOptions: Color(0xFFF59E0B),
    AppRoutes.adminStaffOptions: Color(0xFFF43F5E),
    AppRoutes.adminOtherGroups: Color(0xFF7C3AED),
    AppRoutes.adminEmployeeAttendance: Color(0xFF2563EB),
    AppRoutes.adminKnowYourSchool: Color(0xFF4CAF50),
    AppRoutes.adminQuickDashboardSummary: Color(0xFF1E4D8F),
    AppRoutes.adminMainEdit: Color(0xFFB91C1C),
    AppRoutes.adminQuickMessages: Color(0xFFFF7043),
    AppRoutes.adminOtherOptions: Color(0xFFB91C1C),
    AppRoutes.adminUserProfile: Color(0xFF4F83CC),
    AppRoutes.supportQuery: Color(0xFF6A78A8),
    AppRoutes.adminQuickCalendar: Color(0xFFE53935),
    AppRoutes.adminQuickWriteMessage: Color(0xFFBF360C),
    AppRoutes.adminQuickCheckApproval: Color(0xFF5E7D1F),
    AppRoutes.adminQuickPtm: Color(0xFF5E7D1F),
    AppRoutes.adminQuickGroupsClassBus: Color(0xFFE85D4A),
    AppRoutes.adminQuickTrackUniRoute: Color(0xFF2376A9),
    AppRoutes.adminQuickTrackSp: Color(0xFF2376A9),
    AppRoutes.adminQuickTrack: Color(0xFF2376A9),
  };

  static List<_RoleNavigationItem> _dailyShortcuts(AppLocalizations l10n) => [
    _RoleNavigationItem(
      l10n.messages,
      kIsWeb ? Icons.message : Icons.message_outlined,
      AppRoutes.adminQuickMessages,
    ),
    _RoleNavigationItem(
      l10n.calendar,
      kIsWeb ? Icons.calendar_month : Icons.calendar_month_outlined,
      AppRoutes.adminQuickCalendar,
    ),
    _RoleNavigationItem(
      l10n.writeMessage,
      kIsWeb ? Icons.edit : Icons.edit_note_outlined,
      AppRoutes.adminQuickWriteMessage,
    ),
    _RoleNavigationItem(
      l10n.dashboardSummary,
      kIsWeb ? Icons.dashboard : Icons.dashboard_outlined,
      AppRoutes.adminQuickDashboardSummary,
    ),
    _RoleNavigationItem(
      l10n.checkApprove,
      kIsWeb ? Icons.fact_check : Icons.fact_check_outlined,
      AppRoutes.adminQuickCheckApproval,
    ),
    _RoleNavigationItem(
      l10n.pta,
      kIsWeb ? Icons.groups : Icons.groups_outlined,
      AppRoutes.adminQuickPtm,
    ),
    _RoleNavigationItem(
      l10n.groupsClassBus,
      kIsWeb ? Icons.directions_bus : Icons.directions_bus_outlined,
      AppRoutes.adminQuickGroupsClassBus,
    ),
    _RoleNavigationItem(
      l10n.trackUniRoute,
      kIsWeb ? Icons.directions_bus : Icons.directions_bus_outlined,
      AppRoutes.adminQuickTrackUniRoute,
    ),
    _RoleNavigationItem(
      l10n.track57,
      kIsWeb ? Icons.directions_bus : Icons.directions_bus_outlined,
      AppRoutes.adminQuickTrackSp,
    ),
    _RoleNavigationItem(
      l10n.track,
      kIsWeb ? Icons.directions_bus : Icons.directions_bus_outlined,
      AppRoutes.adminQuickTrack,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final schoolConfig = context.watch<SchoolConfigService>();
    final schoolName = schoolConfig.schoolName.trim().isEmpty
        ? 'MMHSS'
        : schoolConfig.schoolName.trim();
    final accountName =
        (appState.currentUserEmail ?? appState.currentUserId ?? 'Administrator')
            .trim();
    final localizations = AppLocalizations.of(context);
    final profileIndex = items.indexWhere(
      (item) => item.route == AppRoutes.adminUserProfile,
    );
    final bannerSource = schoolConfig.bannerBase64?.trim().isNotEmpty == true
        ? schoolConfig.bannerBase64
        : schoolConfig.posterDisplaySource;
    final bannerHeight = isDashboard ? 280.0 : 124.0;
    final quickOptionCount = isDashboard ? 7 : 6;
    final announcementItems = schoolConfig.runningItems
        .map((item) => NewsItem(title: item, description: ''))
        .toList();

    return Material(
      color: const Color(0xFFF7F9FC),
      child: SizedBox(
        width: width,
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = isDashboard
                        ? constraints.maxWidth >= 520
                              ? 7
                              : constraints.maxWidth >= 350
                              ? 4
                              : 2
                        : constraints.maxWidth < 250
                        ? 2
                        : 3;
                    return SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            key: const ValueKey('admin-school-banner'),
                            height: bannerHeight,
                            child: SafeImageHelper.buildImage(
                              source: bannerSource,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: bannerHeight,
                              alignment: Alignment.center,
                              placeholder: const ColoredBox(
                                color: AppColors.primary,
                              ),
                              fallback: const ColoredBox(
                                color: AppColors.primary,
                                child: Center(
                                  child: Icon(
                                    Icons.school_rounded,
                                    color: Colors.white70,
                                    size: 42,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  schoolName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFF273247),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                const Text(
                                  'ADMIN WORKSPACE',
                                  style: TextStyle(
                                    color: Color(0xFF687386),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                                if (isDashboard) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    schoolConfig.welcome.trim().isNotEmpty
                                        ? schoolConfig.welcome.trim()
                                        : 'Welcome ${appState.currentUserId ?? 'Admin'}',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0xFF5C6678),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (isDashboard) ...[
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 2),
                              child: ImportantNewsMarquee(
                                items: announcementItems,
                                height: 30,
                                horizontalPadding: 8,
                              ),
                            ),
                          ],
                          if (!isDashboard)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                12,
                                16,
                                10,
                              ),
                              child: Material(
                                color: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    isDashboard ? 8 : 12,
                                  ),
                                  side: const BorderSide(
                                    color: Color(0xFFE6EBF2),
                                  ),
                                ),
                                child: InkWell(
                                  onTap: profileIndex < 0
                                      ? null
                                      : () => onSelected(items[profileIndex]),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 20,
                                          backgroundColor: AppColors.primary,
                                          backgroundImage:
                                              appState.profileImageBytes != null
                                              ? MemoryImage(
                                                  appState.profileImageBytes!,
                                                )
                                              : (appState
                                                        .currentUserProfileImageUrl
                                                        ?.trim()
                                                        .isNotEmpty ??
                                                    false)
                                              ? NetworkImage(
                                                  appState
                                                      .currentUserProfileImageUrl!,
                                                )
                                              : null,
                                          onBackgroundImageError:
                                              appState.profileImageBytes !=
                                                      null ||
                                                  (appState
                                                          .currentUserProfileImageUrl
                                                          ?.trim()
                                                          .isNotEmpty ??
                                                      false)
                                              ? (_, _) {}
                                              : null,
                                          child:
                                              appState.profileImageBytes !=
                                                      null ||
                                                  (appState
                                                          .currentUserProfileImageUrl
                                                          ?.trim()
                                                          .isNotEmpty ??
                                                      false)
                                              ? null
                                              : Text(
                                                  accountName.isEmpty
                                                      ? 'A'
                                                      : accountName[0]
                                                            .toUpperCase(),
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                        ),
                                        const SizedBox(width: 11),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'Administrator',
                                                style: TextStyle(
                                                  color: Color(0xFF273247),
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                accountName.isEmpty
                                                    ? 'School administrator'
                                                    : accountName,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  color: Color(0xFF6B7280),
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Icon(
                                          Icons.chevron_right,
                                          color: Color(0xFF8A94A6),
                                          size: 20,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          _buildNavigationSection(
                            context,
                            title: 'Quick Options',
                            entries: items.take(quickOptionCount).toList(),
                            startIndex: 0,
                            selectedIndex: selectedIndex,
                            onSelected: onSelected,
                            columns: columns,
                          ),
                          _buildNavigationSection(
                            context,
                            title: 'Admin Workspace',
                            entries: items.skip(quickOptionCount).toList(),
                            startIndex: quickOptionCount,
                            selectedIndex: selectedIndex,
                            onSelected: onSelected,
                            columns: columns,
                          ),
                          _buildNavigationSection(
                            context,
                            title: 'Daily Shortcuts',
                            entries: [
                              ..._dailyShortcuts(localizations),
                              if (isDashboard)
                                const _RoleNavigationItem(
                                  'Classes & groups',
                                  kIsWeb ? Icons.class_ : Icons.class_outlined,
                                  AppRoutes.adminOtherGroups,
                                ),
                            ],
                            startIndex: 0,
                            selectedIndex: selectedIndex,
                            onSelected: onSelected,
                            columns: columns,
                            currentRouteName: currentRouteName,
                            highlightExactRoute: true,
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    );
                  },
                ),
              ),
              if (showLogout) ...[
                const Divider(height: 1, color: AppColors.divider),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                  child: InkWell(
                    onTap: onLogout,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE05252),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.logout,
                            color: Colors.white,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            AppLocalizations.of(context).logout,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavigationSection(
    BuildContext context, {
    required String title,
    required List<_RoleNavigationItem> entries,
    required int startIndex,
    required int selectedIndex,
    required ValueChanged<_RoleNavigationItem> onSelected,
    required int columns,
    String? currentRouteName,
    bool highlightSelection = true,
    bool highlightExactRoute = false,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              title,
              style: const TextStyle(
                color: Color(0xFF273247),
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: entries.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              mainAxisExtent: 88,
            ),
            itemBuilder: (context, index) {
              final itemIndex = startIndex + index;
              final item = entries[index];
              final matchingNavigationIndex = items.indexWhere(
                (navigationItem) =>
                    navigationItem.route == item.route ||
                    navigationItem.matchRoutes.contains(item.route) ||
                    (navigationItem.matchDescendants &&
                        item.route.startsWith(navigationItem.route)),
              );
              final selected =
                  highlightSelection &&
                  (highlightExactRoute
                      ? currentRouteName == item.route ||
                            currentRouteName?.startsWith('${item.route}/') ==
                                true
                      : matchingNavigationIndex == selectedIndex);
              final colorIndex = matchingNavigationIndex >= 0
                  ? matchingNavigationIndex
                  : itemIndex % _iconColors.length;
              final color =
                  _mobileTileColors[item.route] ??
                  _iconColors[colorIndex % _iconColors.length];
              return Semantics(
                button: true,
                selected: selected,
                label: item.label,
                child: Material(
                  color: selected
                      ? color.withValues(alpha: 0.07)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    onTap: () => onSelected(item),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 5,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              item.icon,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.label,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              color: const Color(0xFF222222),
                              fontSize: 10,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _RoleTopBar extends StatelessWidget {
  const _RoleTopBar({
    required this.pageTitle,
    required this.userId,
    required this.onNotifications,
    required this.onProfile,
    required this.onToggleSidebar,
    required this.sidebarCollapsed,
    required this.isAdmin,
    this.schoolName,
    required this.isDashboard,
  });

  final String pageTitle;
  final String userId;
  final VoidCallback onNotifications;
  final VoidCallback onProfile;
  final VoidCallback? onToggleSidebar;
  final bool sidebarCollapsed;
  final bool isAdmin;
  final String? schoolName;
  final bool isDashboard;

  @override
  Widget build(BuildContext context) {
    final initial = userId.trim().isEmpty
        ? '?'
        : userId.trim()[0].toUpperCase();
    final foregroundColor = isAdmin ? Colors.white : AppColors.primary;
    return Material(
      color: isDashboard
          ? const Color(0xFF303956)
          : isAdmin
          ? AppColors.primary
          : Colors.white,
      child: Container(
        width: double.infinity,
        height: isDashboard ? 50 : 68,
        padding: EdgeInsets.symmetric(horizontal: isDashboard ? 16 : 24),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.divider)),
        ),
        child: Row(
          children: [
            if (onToggleSidebar != null)
              Semantics(
                button: true,
                label: sidebarCollapsed
                    ? 'Expand navigation'
                    : 'Collapse navigation',
                child: IconButton(
                  onPressed: onToggleSidebar,
                  icon: Icon(sidebarCollapsed ? Icons.menu_open : Icons.menu),
                  color: AppColors.primary,
                ),
              ),
            Text(
              schoolName?.trim().isNotEmpty == true
                  ? schoolName!.trim()
                  : 'MMHSS',
              style: TextStyle(
                color: foregroundColor,
                fontSize: 17,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(width: 12),
            Container(width: 1, height: 26, color: AppColors.divider),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                pageTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isAdmin
                      ? Colors.white.withValues(alpha: 0.82)
                      : AppColors.secondaryText,
                  fontSize: 13,
                ),
              ),
            ),
            if (isDashboard)
              Expanded(
                child: ClipRect(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: ImportantNewsMarquee(
                      items: context
                          .watch<SchoolConfigService>()
                          .runningItems
                          .map((item) => NewsItem(title: item, description: ''))
                          .toList(),
                      height: 34,
                      horizontalPadding: 8,
                    ),
                  ),
                ),
              )
            else
              const Spacer(),
            Semantics(
              button: true,
              label: AppLocalizations.of(context).messages,
              child: IconButton(
                onPressed: onNotifications,
                icon: Icon(
                  isAdmin ? Icons.mail_outline : Icons.notifications_none,
                ),
                color: foregroundColor,
              ),
            ),
            const SizedBox(width: 8),
            Semantics(
              button: true,
              label: isAdmin ? 'Profile' : AppLocalizations.of(context).user,
              child: InkWell(
                onTap: onProfile,
                customBorder: const CircleBorder(),
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: isAdmin
                      ? Colors.white.withValues(alpha: 0.18)
                      : AppColors.primary,
                  child: Text(
                    initial,
                    style: TextStyle(
                      color: foregroundColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminDesktopHeader extends StatelessWidget {
  const _AdminDesktopHeader({required this.userName, required this.onProfile});

  final String userName;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final schoolName = context.watch<SchoolConfigService>().schoolName.trim();
    final trimmedName = userName.trim();
    final initial = trimmedName.isEmpty ? 'A' : trimmedName[0].toUpperCase();
    return Material(
      key: const ValueKey('admin-desktop-header'),
      color: const Color(0xFF303956),
      child: SizedBox(
        height: 52,
        width: double.infinity,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              schoolName.isEmpty ? 'MMHSS' : schoolName,
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Semantics(
                  button: true,
                  label: 'Profile: $trimmedName',
                  child: InkWell(
                    key: const ValueKey('admin-desktop-profile'),
                    onTap: onProfile,
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 240),
                            child: Text(
                              trimmedName.isEmpty
                                  ? 'Administrator'
                                  : trimmedName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.18,
                            ),
                            child: Text(
                              initial,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminDesktopFooter extends StatelessWidget {
  const _AdminDesktopFooter({
    required this.currentIndex,
    required this.onBeforeLogout,
    required this.onItemSelected,
  });

  final int currentIndex;
  final VoidCallback onBeforeLogout;
  final ValueChanged<int> onItemSelected;

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: const ValueKey('admin-desktop-footer'),
      child: SizedBox(
        width: double.infinity,
        height: 68,
        child: Overlay(
          initialEntries: [
            OverlayEntry(
              builder: (context) => AdminBottomNavigationBar(
                desktopDashboard: true,
                currentIndex: currentIndex,
                onBeforeLogout: onBeforeLogout,
                onItemSelected: onItemSelected,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
