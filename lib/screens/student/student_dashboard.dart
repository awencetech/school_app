import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/news_item.dart';
import '../../models/group.dart';
import '../../generated/l10n/app_localizations.dart';
import '../../routes/app_router.dart';
import '../../routes/app_routes.dart';
import '../../services/app_state.dart';
import '../../services/school_config_service.dart';
import '../../services/social_url_service.dart';
import '../../services/student_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/safe_image_helper.dart';
import '../../widgets/adaptive_role_shell.dart';
import '../../widgets/admin_bottom_nav.dart';
import '../../widgets/cards/important_news_marquee.dart';
import '../../widgets/desktop_role_dashboard.dart';
import '../../widgets/dashboard_bottom_nav.dart';
import '../../widgets/dashboard_extra_quick_access.dart';
import '../../widgets/dashboard_icon_grid.dart';
import '../../widgets/dashboard_summary_view.dart';
import '../../widgets/main_page_side_separators.dart';
import '../../widgets/help_menu_screen.dart';
import '../../widgets/logout_confirmation_dialog.dart';
import '../../widgets/user_action_popup.dart';
import '../support/support_screen.dart';
import '../announcements/announcements_page.dart';
import '../admin/homework_today_in_class_page.dart';
import '../admin/class_demography_page.dart';
import '../admin/news_letter_page.dart';
import 'student_more_options_screen.dart';

/// Student dashboard screen following the supplied school ERP design system.
class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  int _selectedBottomIndex = 0;
  String _studentName = '';
  String _studentId = '';
  String _studentImageUrl = '';
  bool _studentLoading = true;
  String? _studentError;
  bool _showMoreOptions = false;
  bool _isQuickMenuOpen = false;
  final GlobalKey<NavigatorState> _desktopPanelNavigatorKey =
      GlobalKey<NavigatorState>();

  void _toggleStudentQuickMenu() {
    setState(() => _isQuickMenuOpen = !_isQuickMenuOpen);
  }

  void _closeStudentQuickMenu() {
    if (_isQuickMenuOpen) setState(() => _isQuickMenuOpen = false);
  }

  void _openStudentQuickMenuRoute(String route) {
    _closeStudentQuickMenu();
    _openStudentPanelDestination(route, null);
  }

  Future<void> _logoutFromStudentDashboard() async {
    _closeStudentQuickMenu();
    await confirmAndLogout(context);
  }

  void _navigateStudentRoute(BuildContext context, String route) {
    final desktop =
        kIsWeb &&
        RoleDesktopMode.isEnabled(context) &&
        RoleDesktopMode.isDesktop(context) &&
        MediaQuery.sizeOf(context).width >= 1100;
    final panelNavigator = _desktopPanelNavigatorKey.currentState;
    if (desktop && panelNavigator != null) {
      panelNavigator.pushNamed<void>(route);
      return;
    }
    Navigator.of(context).pushNamed<void>(route);
  }

  void _openStudentPanelDestination(String route, Object? arguments) {
    final navigator = _desktopPanelNavigatorKey.currentState;
    if (navigator != null) {
      navigator.pushNamed<void>(route, arguments: arguments);
      return;
    }
    Navigator.of(context).pushNamed<void>(route, arguments: arguments);
  }

  void _pushStudentPage(BuildContext context, WidgetBuilder builder) {
    final desktop =
        kIsWeb &&
        RoleDesktopMode.isEnabled(context) &&
        RoleDesktopMode.isDesktop(context) &&
        MediaQuery.sizeOf(context).width >= 1100;
    final navigator = desktop
        ? _desktopPanelNavigatorKey.currentState
        : Navigator.of(context);
    navigator?.push<void>(MaterialPageRoute<void>(builder: builder));
  }

  Future<void> _openWebsite(BuildContext context) async {
    final websiteUrl = context.read<SchoolConfigService>().websiteUrl.trim();
    if (websiteUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('School website is not configured yet.')),
      );
      return;
    }

    final uri = Uri.tryParse(websiteUrl);
    if (uri == null || !uri.hasScheme) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('School website URL is invalid.')),
      );
      return;
    }

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open the website right now.')),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _loadStudentInformation();
  }

  Future<void> _loadStudentInformation() async {
    final appState = context.read<AppState>();
    try {
      await appState.initialization.timeout(const Duration(seconds: 6));
    } catch (_) {}
    if (!mounted) return;
    final userId = appState.currentUserId?.trim() ?? '';
    final token = appState.currentAuthToken?.trim() ?? '';
    if (userId.isEmpty || token.isEmpty) {
      if (mounted) {
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil(AppRoutes.main, (route) => false);
        return;
      }
      return;
    }
    setState(() {
      _studentLoading = true;
      _studentError = null;
    });
    try {
      final student = await StudentService().getCurrentProfile(token: token);
      if (!mounted) return;
      setState(() {
        _studentName = student.name.isEmpty ? userId : student.name;
        _studentId = student.studentId.isEmpty ? userId : student.studentId;
        _studentImageUrl = student.imageUrl;
        _studentLoading = false;
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _studentLoading = false;
          _studentError = error.toString().replaceFirst('Exception: ', '');
        });
      }
    }
  }

  Widget _studentPhoto() {
    const fallback = CircleAvatar(
      radius: 27,
      backgroundColor: Colors.black,
      child: Icon(Icons.person, size: 34, color: AppColors.white),
    );
    if (_studentImageUrl.isEmpty) {
      return fallback;
    }
    if (_studentImageUrl.startsWith('data:')) {
      try {
        final comma = _studentImageUrl.indexOf(',');
        if (comma < 0) return fallback;
        return CircleAvatar(
          radius: 27,
          backgroundImage: MemoryImage(
            base64Decode(_studentImageUrl.substring(comma + 1)),
          ),
        );
      } catch (_) {
        return fallback;
      }
    }
    final uri = Uri.tryParse(_studentImageUrl);
    if (uri == null ||
        !const ['http', 'https'].contains(uri.scheme.toLowerCase()) ||
        uri.host.isEmpty) {
      return fallback;
    }
    return ClipOval(
      child: SizedBox(
        width: 54,
        height: 54,
        child: Image.network(
          _studentImageUrl,
          fit: BoxFit.cover,
          loadingBuilder: (_, child, progress) => progress == null
              ? child
              : const Center(
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
          errorBuilder: (_, _, _) => fallback,
        ),
      ),
    );
  }

  Future<void> _openNewsletter(BuildContext context) async {
    if (!context.mounted) return;
    _pushStudentPage(context, (_) => const NewsLetterPage(studentView: true));
  }

  Future<void> _openLibrary(BuildContext context) async {
    if (!context.mounted) return;
    _navigateStudentRoute(context, AppRoutes.adminDashboardLibrary);
  }

  Future<void> _openSocialUrl(
    BuildContext context, {
    required Future<String> Function() fetcher,
    required String missingText,
    required String invalidText,
    required String openFailureText,
  }) async {
    try {
      final url = (await fetcher()).trim();
      if (url.isEmpty) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(missingText)));
        return;
      }

      final uri = Uri.tryParse(url);
      if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(invalidText)));
        return;
      }

      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(openFailureText)));
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(openFailureText)));
    }
  }

  Future<void> _openFacebook(BuildContext context) => _openSocialUrl(
    context,
    fetcher: SocialUrlService().getFacebookUrl,
    missingText: 'Facebook link is not available.',
    invalidText: 'Facebook link is invalid.',
    openFailureText: 'Unable to open Facebook link.',
  );

  Future<void> _openYoutube(BuildContext context) => _openSocialUrl(
    context,
    fetcher: SocialUrlService().getYoutubeUrl,
    missingText: 'YouTube link is not available.',
    invalidText: 'YouTube link is invalid.',
    openFailureText: 'Unable to open YouTube link.',
  );

  Future<void> _openInstagram(BuildContext context) => _openSocialUrl(
    context,
    fetcher: SocialUrlService().getInstagramUrl,
    missingText: 'Instagram link is not available.',
    invalidText: 'Instagram link is invalid.',
    openFailureText: 'Unable to open Instagram link.',
  );

  Future<void> _openWhatsapp(BuildContext context) async {
    try {
      final config = await SocialUrlService().getWhatsappConfig();
      final phone = (config['phoneNumber'] ?? '').trim();
      if (phone.isEmpty) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('WhatsApp link is not available.')),
        );
        return;
      }

      final message = (config['text'] ?? '').trim();
      final uri = Uri.parse(
        'https://wa.me/$phone${message.isEmpty ? '' : '?text=${Uri.encodeComponent(message)}'}',
      );
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to open WhatsApp.')),
        );
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Unable to open WhatsApp.')));
    }
  }

  Widget _studentQuickAction(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required String title,
    required String details,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap:
          onTap ??
          () => _pushStudentPage(
            context,
            (_) => _StudentQuickAccessDetailsPage(
              icon: icon,
              color: color,
              title: title,
              details: details,
            ),
          ),
      child: _QuickAction(icon: icon, label: label, color: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final config = context.watch<SchoolConfigService>();
    final schoolName = config.schoolName.trim();
    final headerSchoolName = schoolName.isEmpty ? 'MMHSS' : schoolName;
    final dashboardHeaderName = config.dashboardHeaderDisplayName;
    final desktopDashboard =
        kIsWeb &&
        RoleDesktopMode.isEnabled(context) &&
        RoleDesktopMode.isDesktop(context) &&
        MediaQuery.sizeOf(context).width >= 1100;

    Future<void> onBottomNavigation(int index) async {
      if (index == 4) {
        await confirmAndLogout(context);
        return;
      }

      setState(() {
        _selectedBottomIndex = index;
      });
      if (desktopDashboard && index == 0) {
        _desktopPanelNavigatorKey.currentState?.popUntil(
          (route) => route.isFirst,
        );
        setState(() => _showMoreOptions = false);
      }
    }

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: desktopDashboard
          ? AppBar(
              backgroundColor: const Color(0xFF303C5C),
              foregroundColor: Colors.white,
              toolbarHeight: 56,
              centerTitle: true,
              title: Text(
                dashboardHeaderName,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => confirmAndLogout(context),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white.withValues(alpha: 0.82),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size(44, 44),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'Logout',
                    style: GoogleFonts.poppins(
                      color: Colors.white.withValues(alpha: 0.82),
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
              automaticallyImplyLeading: false,
            )
          : AppBar(
              backgroundColor: AppColors.topBar,
              foregroundColor: Colors.white,
              centerTitle: true,
              title: Text(dashboardHeaderName, style: AppTextStyles.appTitle),
              automaticallyImplyLeading: false,
            ),
      body: Stack(
        children: [
          _selectedBottomIndex == 2
              ? const MainPageSideSeparators(child: HelpMenuScreen())
              : _selectedBottomIndex == 3
              ? const MainPageSideSeparators(child: SupportScreen())
              : MainPageSideSeparators(
                  enabled: !desktopDashboard,
                  child: ResponsiveRoleDashboardScrollView(
                    desktop: desktopDashboard,
                    padding: const EdgeInsets.fromLTRB(0, 0, 0, 16),
                    leftContent: _showMoreOptions
                        ? StudentMoreOptionsScreen(
                            embedded: true,
                            onPanelBack: () =>
                                setState(() => _showMoreOptions = false),
                            onOpenDestination: _openStudentPanelDestination,
                          )
                        : Column(
                            children: [
                              // Poster from school config (if set)
                              if (config.posterDisplaySource != null &&
                                  config.posterDisplaySource!.isNotEmpty)
                                Padding(
                                  padding: EdgeInsets.zero,
                                  child: SizedBox(
                                    width: double.infinity,
                                    height: desktopDashboard ? 280 : 220,
                                    child: _buildPosterWidget(
                                      config.posterDisplaySource!,
                                    ),
                                  ),
                                )
                              else if (desktopDashboard)
                                SizedBox(
                                  width: double.infinity,
                                  height: 280,
                                  child: ColoredBox(
                                    color: const Color(0xFF303956),
                                    child: Center(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.school_rounded,
                                            color: Colors.white70,
                                            size: 42,
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            headerSchoolName,
                                            style: GoogleFonts.poppins(
                                              color: Colors.white,
                                              fontSize: 18,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                )
                              else
                                const SizedBox.shrink(),
                              const SizedBox(height: 4),
                              Text(
                                headerSchoolName,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primaryText,
                                ),
                              ),
                              const SizedBox(height: 12),
                              ImportantNewsMarquee(
                                items: config.runningItems
                                    .map(
                                      (t) =>
                                          NewsItem(title: t, description: ''),
                                    )
                                    .toList(),
                                height: 30,
                                horizontalPadding: 0,
                                seamlessLoop: true,
                              ),
                              const SizedBox(height: 16),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  0,
                                  16,
                                  0,
                                ),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: const _DashboardSectionTitle(
                                    title: 'Quick Access',
                                    icon: Icons.dashboard_outlined,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  0,
                                  16,
                                  0,
                                ),
                                child: DashboardExtraQuickAccess(
                                  crossAxisCount: desktopDashboard ? 7 : 8,
                                  compactWeb: desktopDashboard,
                                  leadingItems: [
                                    GestureDetector(
                                      onTap: () => _navigateStudentRoute(
                                        context,
                                        AppRoutes.studentDashboardMessages,
                                      ),
                                      child: _QuickAction(
                                        icon: Icons.message,
                                        label: l10n.messages,
                                        color: Color(0xFFFF7043),
                                      ),
                                    ),
                                    _studentQuickAction(
                                      context,
                                      icon: Icons.calendar_month,
                                      label: l10n.calendar,
                                      color: Color(0xFFE53935),
                                      title: 'Event Calendar',
                                      details:
                                          'View upcoming school events and important dates.',
                                      onTap: () => _navigateStudentRoute(
                                        context,
                                        AppRoutes.studentDashboardCalendar,
                                      ),
                                    ),
                                    _studentQuickAction(
                                      context,
                                      icon: Icons.dashboard,
                                      label: l10n.dashboardSummary,
                                      color: Color(0xFF1E4D8F),
                                      title: 'Student Dashboard',
                                      details:
                                          'Your student dashboard provides quick access to school activities, messages, and student information.',
                                      onTap: () => _navigateStudentRoute(
                                        context,
                                        AppRoutes
                                            .studentDashboardDashboardSummaryInfo,
                                      ),
                                    ),
                                    _studentQuickAction(
                                      context,
                                      icon: Icons.edit,
                                      label: l10n.writeMessage,
                                      color: Color(0xFFBF360C),
                                      title: 'Write Message',
                                      details:
                                          'Create and send a message to your school or teachers.',
                                      onTap: () => _navigateStudentRoute(
                                        context,
                                        AppRoutes.studentDashboardWriteMessage,
                                      ),
                                    ),
                                    _studentQuickAction(
                                      context,
                                      icon: Icons.assignment,
                                      label: 'Request',
                                      color: Color(0xFFF4B400),
                                      title: 'Request Message',
                                      details:
                                          'View and submit requests to the school.',
                                      onTap: () => _navigateStudentRoute(
                                        context,
                                        AppRoutes.studentDashboardRequest,
                                      ),
                                    ),
                                    _studentQuickAction(
                                      context,
                                      icon: Icons.fact_check,
                                      label: 'Campaign Survey',
                                      color: Color(0xFF8D6E63),
                                      title: 'Campaigns and Surveys',
                                      details:
                                          'Read active campaigns and surveys, then respond when required.',
                                      onTap: () => _navigateStudentRoute(
                                        context,
                                        AppRoutes
                                            .studentDashboardCampaignSurvey,
                                      ),
                                    ),
                                    _studentQuickAction(
                                      context,
                                      icon: Icons.assignment_turned_in,
                                      label: l10n.pta,
                                      color: Color(0xFF5E7D1F),
                                      title: 'PTM Status',
                                      details:
                                          'Check parent-teacher meeting status and related updates.',
                                      onTap: () => _navigateStudentRoute(
                                        context,
                                        AppRoutes.studentDashboardPtm,
                                      ),
                                    ),
                                  ],
                                  onGroupClassBusTap: () => _navigateStudentRoute(
                                    context,
                                    AppRoutes
                                        .studentDashboardGroupsClassDiscussion,
                                  ),
                                  showCheckApprove: false,
                                  onUniRouteZ2Tap: () => _navigateStudentRoute(
                                    context,
                                    AppRoutes.studentDashboardTrackUniRoute22,
                                  ),
                                  onSp7Tap: () => _navigateStudentRoute(
                                    context,
                                    AppRoutes.studentDashboardTrackSp7,
                                  ),
                                  onTrackTap: () => _navigateStudentRoute(
                                    context,
                                    AppRoutes.studentDashboardTrack,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const _DashboardSectionTitle(
                                      title: 'Student Information',
                                      icon: Icons.person_outline,
                                    ),
                                    const SizedBox(height: 12),
                                    if (_studentLoading)
                                      const SizedBox(
                                        height: 54,
                                        child: Center(
                                          child: SizedBox(
                                            width: 22,
                                            height: 22,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          ),
                                        ),
                                      )
                                    else if (_studentError != null)
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.error_outline,
                                            color: Colors.red,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              _studentError!,
                                              style: GoogleFonts.poppins(
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            onPressed: _loadStudentInformation,
                                            icon: const Icon(Icons.refresh),
                                            tooltip: 'Retry',
                                          ),
                                        ],
                                      )
                                    else
                                      Row(
                                        children: [
                                          _studentPhoto(),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  _studentName,
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w500,
                                                    color: const Color(
                                                      0xFF222222,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 1),
                                                Text(
                                                  _studentId,
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w400,
                                                    color: const Color(
                                                      0xFF5F6368,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    const SizedBox(height: 8),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      child: DashboardIconGrid.builder(
                                        itemCount: 6,
                                        crossAxisCount: 3,
                                        compactWeb: desktopDashboard,
                                        maxWebColumns: 7,
                                        mainAxisExtent: 74,
                                        itemBuilder: (context, index) {
                                          final items = [
                                            GestureDetector(
                                              onTap: () =>
                                                  _navigateStudentRoute(
                                                    context,
                                                    AppRoutes
                                                        .studentDashboardInfo,
                                                  ),
                                              child: const _InfoChip(
                                                icon: Icons.info,
                                                label: 'Student Info',
                                                iconColor: Color(0xFF22C8C8),
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: () => _navigateStudentRoute(
                                                context,
                                                AppRoutes
                                                    .studentDashboardAttendance,
                                              ),
                                              child: const _InfoChip(
                                                icon: Icons.calendar_today,
                                                label: 'Attendance',
                                                iconColor: Color(0xFFF57C00),
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: () => _navigateStudentRoute(
                                                context,
                                                AppRoutes
                                                    .studentDashboardExamResults,
                                              ),
                                              child: const _InfoChip(
                                                icon: Icons.bar_chart,
                                                label: 'Exam Results',
                                                iconColor: Color(0xFF2E7D32),
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: () =>
                                                  _navigateStudentRoute(
                                                    context,
                                                    AppRoutes
                                                        .studentDashboardDiary,
                                                  ),
                                              child: const _InfoChip(
                                                icon: Icons.menu_book,
                                                label: 'Student Diary',
                                                iconColor: Color(0xFF26C6DA),
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: () => _navigateStudentRoute(
                                                context,
                                                AppRoutes
                                                    .studentDashboardFacultyFeedback,
                                              ),
                                              child: const _InfoChip(
                                                icon: Icons.feedback,
                                                label: 'Faculty Feedback',
                                                iconColor: Color(0xFF1E88E5),
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: () =>
                                                  _navigateStudentRoute(
                                                    context,
                                                    AppRoutes
                                                        .studentDashboardMenu,
                                                  ),
                                              child: const _InfoChip(
                                                icon: Icons.more_horiz,
                                                label: 'More Info',
                                                iconColor: Color(0xFFFF5252),
                                              ),
                                            ),
                                          ];
                                          return items[index];
                                        },
                                      ),
                                    ),
                                    const Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      child: Divider(
                                        height: 1,
                                        color: Color(0xFFE0E4EB),
                                      ),
                                    ),
                                    const _DashboardSectionTitle(
                                      title: 'Classes/Groups',
                                      icon: Icons.groups_outlined,
                                    ),
                                    const SizedBox(height: 10),
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                          maxWidth: desktopDashboard
                                              ? 340
                                              : double.infinity,
                                        ),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: AppColors.white,
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            border: Border.all(
                                              color: AppColors.border,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: AppColors.primary
                                                    .withValues(alpha: 0.06),
                                                blurRadius: 12,
                                                offset: const Offset(0, 4),
                                              ),
                                            ],
                                          ),
                                          padding: const EdgeInsets.fromLTRB(
                                            10,
                                            8,
                                            10,
                                            8,
                                          ),
                                          child: DashboardIconGrid(
                                            crossAxisCount: 3,
                                            maxWebColumns: 3,
                                            compactWeb: desktopDashboard,
                                            mainAxisExtent: 74,
                                            children: [
                                              GestureDetector(
                                                onTap: () =>
                                                    _navigateStudentRoute(
                                                      context,
                                                      AppRoutes.groupClassMenu,
                                                    ),
                                                child: const _ClassTile(
                                                  icon: Icons.group,
                                                  label: 'Group/Class',
                                                  value: 'Grade 10 C',
                                                  color: Color(0xFF3B8E3C),
                                                ),
                                              ),
                                              GestureDetector(
                                                onTap: () => _pushStudentPage(
                                                  context,
                                                  (_) =>
                                                      const HomeworkTodayInClassPage(
                                                        groupId: 'grade-10-c',
                                                        groupName: '10 C',
                                                        groupYear: '2026-27',
                                                        initialTabIndex: 0,
                                                      ),
                                                ),
                                                child: const _ClassTile(
                                                  icon: Icons.message,
                                                  label: 'HW/CW',
                                                  value: 'Messages',
                                                  color: Color(0xFFE64A19),
                                                ),
                                              ),
                                              GestureDetector(
                                                onTap: () {
                                                  if (desktopDashboard) {
                                                    setState(
                                                      () => _showMoreOptions =
                                                          true,
                                                    );
                                                  } else {
                                                    _navigateStudentRoute(
                                                      context,
                                                      AppRoutes
                                                          .studentMoreOptions,
                                                    );
                                                  }
                                                },
                                                child: const _ClassTile(
                                                  icon: Icons.more_horiz,
                                                  label: 'More',
                                                  value: 'Options',
                                                  color: Color(0xFF607D8B),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    _DashboardSectionTitle(
                                      title: l10n.knowYourSchool,
                                      icon: Icons.school_outlined,
                                    ),
                                    const SizedBox(height: 10),
                                    DashboardIconGrid(
                                      compactWeb: desktopDashboard,
                                      maxWebColumns: desktopDashboard
                                          ? 7
                                          : null,
                                      children: [
                                        _SchoolLinkTile(
                                          icon: Icons.language,
                                          label: l10n.website,
                                          color: Color(0xFF2E7D32),
                                          onTap: () => _openWebsite(context),
                                        ),
                                        _SchoolLinkTile(
                                          icon: Icons.school,
                                          label: l10n.schoolHandbook,
                                          color: Color(0xFF1E4D8F),
                                          onTap: () => _navigateStudentRoute(
                                            context,
                                            AppRoutes.studentDashboardHandbook,
                                          ),
                                        ),
                                        _SchoolLinkTile(
                                          icon: Icons.event,
                                          label: l10n.eventsCalendar,
                                          color: Color(0xFFD32F2F),
                                          onTap: () => _navigateStudentRoute(
                                            context,
                                            AppRoutes.studentDashboardCalendar,
                                          ),
                                        ),
                                        _SchoolLinkTile(
                                          icon: Icons.folder_copy_outlined,
                                          label: l10n.schoolResources,
                                          color: Color(0xFFB97A00),
                                          onTap: () => _navigateStudentRoute(
                                            context,
                                            AppRoutes
                                                .studentMenuStudentResources,
                                          ),
                                        ),
                                        _SchoolLinkTile(
                                          icon: Icons.newspaper,
                                          label: l10n.newsletter,
                                          color: Color(0xFF5C84C3),
                                          onTap: () => _openNewsletter(context),
                                        ),
                                        _SchoolLinkTile(
                                          icon: Icons.announcement,
                                          label: l10n.announcement,
                                          color: Color(0xFF795548),
                                          onTap: () => _pushStudentPage(
                                            context,
                                            (_) => const AnnouncementsPage(
                                              studentView: true,
                                            ),
                                          ),
                                        ),
                                        _SchoolLinkTile(
                                          icon: Icons.people,
                                          label: l10n.demography,
                                          color: Color(0xFF6A1B9A),
                                          onTap: () => _pushStudentPage(
                                            context,
                                            (_) => ClassDemographyPage(
                                              group: Group(
                                                id: 'grade-10-c',
                                                name: 'Grade 10 C',
                                                year: '2026-27',
                                              ),
                                              isStaffView: true,
                                            ),
                                          ),
                                        ),
                                        _SchoolLinkTile(
                                          icon: Icons.facebook,
                                          label: l10n.facebook,
                                          color: Color(0xFF3B5998),
                                          onTap: () => _openFacebook(context),
                                        ),
                                        _SchoolLinkTile(
                                          icon: Icons.ondemand_video,
                                          label: l10n.youtube,
                                          color: Color(0xFFD32F2F),
                                          onTap: () => _openYoutube(context),
                                        ),
                                        _SchoolLinkTile(
                                          icon: Icons.chat,
                                          label: l10n.whatsapp,
                                          color: Color(0xFF25D366),
                                          onTap: () => _openWhatsapp(context),
                                        ),
                                        _SchoolLinkTile(
                                          icon: Icons.camera_alt,
                                          label: l10n.instagram,
                                          color: Color(0xFFE1306C),
                                          onTap: () => _openInstagram(context),
                                        ),
                                        _SchoolLinkTile(
                                          icon: Icons.library_books,
                                          label: l10n.library,
                                          color: Color(0xFF795548),
                                          onTap: () => _openLibrary(context),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                    rightPanel: Navigator(
                      key: _desktopPanelNavigatorKey,
                      initialRoute: Navigator.defaultRouteName,
                      onGenerateRoute: (settings) {
                        if (settings.name == Navigator.defaultRouteName) {
                          return MaterialPageRoute<void>(
                            settings: settings,
                            builder: (_) => MainPageSideSeparators(
                              child: DashboardSummaryView(
                                initialRole: 'student',
                                onBack: () => _desktopPanelNavigatorKey
                                    .currentState
                                    ?.pop(),
                              ),
                            ),
                          );
                        }
                        return AppRouter.onGenerateRoute(settings);
                      },
                    ),
                  ),
                ),
          if (_isQuickMenuOpen)
            Positioned.fill(
              child: GestureDetector(
                onTap: _closeStudentQuickMenu,
                child: const ColoredBox(color: Colors.transparent),
              ),
            ),
          if (_isQuickMenuOpen) _buildStudentQuickMenuPopup(),
        ],
      ),
      bottomNavigationBar: AdminBottomNavigationBar(
        desktopDashboard: desktopDashboard,
        quickMenuEnabled: true,
        onBeforeUserMenuToggle: () {
          showUserActionPopup(context);
        },
        currentIndex: _selectedBottomIndex,
        onItemSelected: (index) {
          if (index == 4) {
            if (desktopDashboard) {
              _toggleStudentQuickMenu();
            } else {
              Navigator.of(context).pushNamed(AppRoutes.studentMoreOptions);
            }
            return;
          }
          onBottomNavigation(index);
        },
      ),
    );
  }

  Widget _buildStudentQuickMenuPopup() {
    final l10n = AppLocalizations.of(context);
    return Positioned(
      left: 12,
      right: 12,
      bottom: 8,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) => Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 8 * (1 - value)),
                child: child,
              ),
            ),
            child: Material(
              key: const ValueKey('student-quick-menu-popup'),
              color: Colors.white,
              elevation: 10,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFE0E4EB)),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _StudentQuickMenuAction(
                        icon: Icons.mail_outline,
                        label: 'Messages',
                        color: const Color(0xFFFF7043),
                        onTap: () => _openStudentQuickMenuRoute(
                          AppRoutes.studentDashboardMessages,
                        ),
                      ),
                    ),
                    Expanded(
                      child: _StudentQuickMenuAction(
                        icon: Icons.calendar_month_outlined,
                        label: 'Calendar',
                        color: const Color(0xFFAB1B1B),
                        onTap: () => _openStudentQuickMenuRoute(
                          AppRoutes.studentDashboardCalendar,
                        ),
                      ),
                    ),
                    Expanded(
                      child: _StudentQuickMenuAction(
                        icon: Icons.pie_chart_outline,
                        label: 'Dashboard\nSummary',
                        color: const Color(0xFF123C78),
                        onTap: () => _openStudentQuickMenuRoute(
                          AppRoutes.studentDashboardDashboardSummaryInfo,
                        ),
                      ),
                    ),
                    Expanded(
                      child: _StudentQuickMenuAction(
                        icon: Icons.logout_rounded,
                        label: l10n.logout,
                        color: const Color(0xFFE00000),
                        onTap: _logoutFromStudentDashboard,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPosterWidget(String posterSource) {
    return SafeImageHelper.buildImage(
      source: posterSource,
      fit: BoxFit.cover,
      placeholder: Container(color: AppColors.divider),
      fallback: Container(
        color: AppColors.divider,
        child: const Center(child: Text('School Poster')),
      ),
    );
  }
}

class _StudentQuickMenuAction extends StatefulWidget {
  const _StudentQuickMenuAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  State<_StudentQuickMenuAction> createState() =>
      _StudentQuickMenuActionState();
}

class _StudentQuickMenuActionState extends State<_StudentQuickMenuAction> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(8),
        hoverColor: const Color(0x10303C5C),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: _hovered ? 1.08 : 1,
                duration: const Duration(milliseconds: 140),
                curve: Curves.easeOut,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: widget.color,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(widget.icon, size: 16, color: Colors.white),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: GoogleFonts.poppins(
                  fontSize: 9,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF222222),
                  decoration: _hovered
                      ? TextDecoration.underline
                      : TextDecoration.none,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StudentQuickAccessDetailsPage extends StatelessWidget {
  const _StudentQuickAccessDetailsPage({
    required this.icon,
    required this.color,
    required this.title,
    required this.details,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String details;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.topBar,
        centerTitle: true,
        title: Text(
          context.watch<SchoolConfigService>().schoolName,
          style: AppTextStyles.appTitle,
        ),
        leading: IconButton(
          onPressed: () => navigateBack(context),
          icon: const Icon(Icons.arrow_back, color: AppColors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Icon(icon, color: AppColors.white, size: 23),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryText,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              details,
              style: GoogleFonts.poppins(
                fontSize: 13,
                height: 1.5,
                color: AppColors.secondaryText,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: ReusableBottomNavigationBar(
        currentIndex: 2,
        onItemSelected: (index) async {
          if (index == 4) {
            await confirmAndLogout(context);
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'User'),
          BottomNavigationBarItem(icon: Icon(Icons.info), label: 'Help'),
          BottomNavigationBarItem(icon: Icon(Icons.help), label: 'Support'),
          BottomNavigationBarItem(
            icon: Icon(Icons.logout),
            label: 'Quick Menu',
          ),
        ],
      ),
    );
  }
}

class _DashboardSectionTitle extends StatelessWidget {
  const _DashboardSectionTitle({required this.title, this.icon});

  final String title;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final sectionIcon = icon ?? Icons.dashboard_outlined;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 10),
          child: Divider(height: 1, thickness: 1, color: Color(0xFFE0E4EB)),
        ),
        Row(
          children: [
            Icon(sectionIcon, size: 16, color: const Color(0xFF303C5C)),
            const SizedBox(width: 8),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF303C5C),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DashboardShortcutHoverTile(
      color: color,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: AppColors.white),
          ),
          const SizedBox(height: 4),
          DashboardShortcutLabel(
            label: label,
            maxLines: 3,
            overflow: TextOverflow.visible,
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF222222),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.iconColor,
  });

  final IconData icon;
  final String label;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return DashboardShortcutHoverTile(
      color: iconColor,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: iconColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: AppColors.white),
          ),
          const SizedBox(height: 4),
          DashboardShortcutLabel(
            label: label,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF222222),
            ),
          ),
        ],
      ),
    );
  }
}

class _ClassTile extends StatelessWidget {
  const _ClassTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DashboardShortcutHoverTile(
      color: color,
      child: Column(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: AppColors.white),
          ),
          const SizedBox(height: 4),
          DashboardShortcutLabel(
            label: label,
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF222222),
            ),
          ),
          const SizedBox(height: 2),
          DashboardShortcutLabel(
            label: value,
            style: GoogleFonts.poppins(
              fontSize: 9,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF5F6368),
            ),
          ),
        ],
      ),
    );
  }
}

class _SchoolLinkTile extends StatelessWidget {
  const _SchoolLinkTile({
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return DashboardShortcutHoverTile(
      color: color,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 16, color: AppColors.white),
            ),
            const SizedBox(height: 4),
            DashboardShortcutLabel(
              label: label,
              maxLines: 3,
              overflow: TextOverflow.visible,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF222222),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
