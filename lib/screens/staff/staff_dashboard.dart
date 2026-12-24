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
import '../admin/news_letter_page.dart';
import '../../services/app_state.dart';
import '../../services/class_service.dart';
import '../../services/school_config_service.dart';
import '../../services/staff_service.dart';
import '../../services/staff_access_service.dart';
import '../../services/social_url_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/safe_image_helper.dart';
import '../../widgets/adaptive_role_shell.dart';
import '../../widgets/admin_bottom_nav.dart';
import '../../widgets/cards/important_news_marquee.dart';
import '../../widgets/desktop_role_dashboard.dart';
import '../../widgets/dashboard_extra_quick_access.dart';
import '../../widgets/dashboard_icon_grid.dart';
import '../../widgets/dashboard_summary_view.dart';
import '../../widgets/main_page_side_separators.dart';
import '../../widgets/user_action_popup.dart';
import '../../widgets/help_menu_screen.dart';
import '../../widgets/logout_confirmation_dialog.dart';
import '../messages/messages_page.dart';
import '../support/support_screen.dart';
import '../admin/class_demography_page.dart';

/// Staff dashboard screen matching the supplied design.
class StaffDashboard extends StatefulWidget {
  const StaffDashboard({super.key});

  @override
  State<StaffDashboard> createState() => _StaffDashboardState();
}

class _StaffDashboardState extends State<StaffDashboard> {
  int _selectedBottomIndex = 0;
  String _staffName = 'Staff name';
  String _staffId = '';
  String _staffImageUrl = '';
  bool _staffLoading = true;
  String? _staffError;
  bool _assignedClassLoading = true;
  String? _assignedClassDisplay;
  Group? _assignedGroup;
  bool _showMoreOptions = false;
  bool _isQuickMenuOpen = false;
  String? _assignedClassError;
  final GlobalKey<NavigatorState> _desktopPanelNavigatorKey =
      GlobalKey<NavigatorState>();

  bool _isDesktopDashboard(BuildContext context) =>
      kIsWeb &&
      RoleDesktopMode.isEnabled(context) &&
      RoleDesktopMode.isDesktop(context) &&
      MediaQuery.sizeOf(context).width >= 1100;

  void _openStaffPanelDestination(String route, Object? arguments) {
    final navigator = _desktopPanelNavigatorKey.currentState;
    if (navigator != null) {
      navigator.pushNamed<void>(route, arguments: arguments);
      return;
    }
    Navigator.of(context).pushNamed<void>(route, arguments: arguments);
  }

  void _toggleStaffQuickMenu() {
    setState(() => _isQuickMenuOpen = !_isQuickMenuOpen);
  }

  void _closeStaffQuickMenu() {
    if (_isQuickMenuOpen) setState(() => _isQuickMenuOpen = false);
  }

  void _openStaffQuickMenuRoute(String route) {
    _closeStaffQuickMenu();
    _openStaffPanelDestination(route, null);
  }

  Future<void> _logoutFromStaffDashboard() async {
    _closeStaffQuickMenu();
    await confirmAndLogout(context);
  }

  void _navigateStaffRoute(
    BuildContext context,
    String route, {
    Object? arguments,
  }) {
    final navigator = _isDesktopDashboard(context)
        ? _desktopPanelNavigatorKey.currentState
        : null;
    if (navigator != null) {
      navigator.pushNamed<void>(route, arguments: arguments);
      return;
    }
    Navigator.of(context).pushNamed<void>(route, arguments: arguments);
  }

  void _pushStaffPage(BuildContext context, WidgetBuilder builder) {
    final navigator = _isDesktopDashboard(context)
        ? _desktopPanelNavigatorKey.currentState
        : null;
    final route = MaterialPageRoute<void>(builder: builder);
    if (navigator != null) {
      navigator.push(route);
      return;
    }
    Navigator.of(context).push(route);
  }

  @override
  void initState() {
    super.initState();
    _loadStaffInformation();
    _loadAssignedClass();
  }

  Future<void> _loadAssignedClass() async {
    try {
      final access = await StaffAccessService().getMine();
      final assignedIds = access.classTeacherIds.toSet();
      if (assignedIds.isEmpty) {
        if (!mounted) return;
        setState(() {
          _assignedClassLoading = false;
          _assignedClassDisplay = null;
        });
        return;
      }

      final classes = await ClassService().getClasses(refresh: true);
      final assignedClass = classes.cast<Group?>().firstWhere(
        (item) => item != null && assignedIds.contains(_classReference(item)),
        orElse: () => null,
      );
      if (!mounted) return;
      setState(() {
        _assignedClassLoading = false;
        _assignedGroup = assignedClass;
        _assignedClassDisplay = assignedClass == null
            ? null
            : _formatAssignedClass(assignedClass);
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _assignedClassLoading = false;
        _assignedClassError = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  String _classReference(Group group) =>
      group.id.trim().isNotEmpty ? group.id.trim() : group.databaseId.trim();

  String _formatAssignedClass(Group group) {
    final className = group.name.trim().isNotEmpty
        ? group.name.trim()
        : group.id.trim();
    final year = group.year.trim();
    return [className, year].where((value) => value.isNotEmpty).join(' ');
  }

  Widget _assignedClassTitle() {
    final text = _assignedClassLoading
        ? 'Loading...'
        : _assignedClassError != null
        ? 'Unable to load class'
        : _assignedClassDisplay ?? 'No Main Class Assigned';
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF222222),
      ),
    );
  }

  Future<void> _loadStaffInformation() async {
    final appState = context.read<AppState>();
    try {
      await appState.initialization.timeout(const Duration(seconds: 6));
    } catch (_) {}
    if (!mounted) return;
    final userId = appState.currentUserId?.trim() ?? '';
    final token = appState.currentAuthToken?.trim() ?? '';
    if (userId.isEmpty || token.isEmpty) {
      setState(() {
        _staffLoading = false;
        _staffName = userId.isEmpty ? 'Staff name' : userId;
        _staffId = userId;
        _staffError = null;
      });
      return;
    }
    try {
      final staff = await StaffService().getCurrentProfile(token: token);
      if (!mounted) return;
      setState(() {
        _staffName = staff.name.isEmpty ? userId : staff.name;
        _staffId = staff.employeeId.isEmpty ? userId : staff.employeeId;
        _staffImageUrl = staff.imageUrl;
        _staffLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _staffLoading = false;
        _staffName = userId.isEmpty ? 'Staff name' : userId;
        _staffId = userId;
        _staffError = null;
      });
    }
  }

  Widget _staffPhoto() {
    const fallback = CircleAvatar(
      radius: 27,
      backgroundColor: Colors.black,
      child: Icon(Icons.person, size: 34, color: AppColors.white),
    );
    if (_staffImageUrl.isEmpty) return fallback;
    if (_staffImageUrl.startsWith('data:')) {
      try {
        final comma = _staffImageUrl.indexOf(',');
        if (comma < 0) return fallback;
        return CircleAvatar(
          radius: 27,
          backgroundImage: MemoryImage(
            base64Decode(_staffImageUrl.substring(comma + 1)),
          ),
        );
      } catch (_) {
        return fallback;
      }
    }
    final uri = Uri.tryParse(_staffImageUrl);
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
          _staffImageUrl,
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

  Future<void> _openWebsite(BuildContext context) async {
    await _openUrl(
      context,
      context.read<SchoolConfigService>().websiteUrl,
      'School website link is not available.',
    );
  }

  Future<void> _openSocialUrl(
    BuildContext context,
    Future<String> Function() fetcher,
    String unavailableMessage,
  ) async {
    try {
      final url = await fetcher();
      if (!context.mounted) return;
      await _openUrl(context, url, unavailableMessage);
    } catch (_) {
      if (context.mounted) {
        _showMessage(context, unavailableMessage, error: true);
      }
    }
  }

  Future<void> _openWhatsapp(BuildContext context) async {
    try {
      final config = await SocialUrlService().getWhatsappConfig();
      final phone = (config['phoneNumber'] ?? '').replaceAll(
        RegExp(r'[^0-9]'),
        '',
      );
      if (phone.isEmpty) {
        if (context.mounted) {
          _showMessage(context, 'WhatsApp link is not available.', error: true);
        }
        return;
      }
      final text = (config['text'] ?? '').trim();
      final uri = Uri.parse(
        'https://wa.me/$phone${text.isEmpty ? '' : '?text=${Uri.encodeComponent(text)}'}',
      );
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
          context.mounted) {
        _showMessage(context, 'Unable to open WhatsApp.', error: true);
      }
    } catch (_) {
      if (context.mounted) {
        _showMessage(context, 'WhatsApp link is not available.', error: true);
      }
    }
  }

  Future<void> _openUrl(
    BuildContext context,
    String value,
    String unavailableMessage,
  ) async {
    final uri = Uri.tryParse(value.trim());
    if (uri == null ||
        !const ['http', 'https'].contains(uri.scheme.toLowerCase()) ||
        uri.host.isEmpty) {
      if (context.mounted) {
        _showMessage(context, unavailableMessage, error: true);
      }
      return;
    }
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
        context.mounted) {
      _showMessage(context, 'Unable to open the link.', error: true);
    }
  }

  void _showMessage(
    BuildContext context,
    String message, {
    bool error = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red.shade700 : null,
      ),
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
      _closeStaffQuickMenu();
      if (index == 1 && context.read<AppState>().isLoggedIn) {
        showUserActionPopup(context);
        return;
      }

      if (index == 2) {
        setState(() => _selectedBottomIndex = 2);
        return;
      }

      if (index == 4) {
        await confirmAndLogout(context);
        return;
      }

      if (desktopDashboard && index == 0) {
        _desktopPanelNavigatorKey.currentState?.popUntil(
          (route) => route.isFirst,
        );
        setState(() => _showMoreOptions = false);
      }

      setState(() {
        _selectedBottomIndex = index;
      });
    }

    return PopScope(
      canPop: !desktopDashboard && !_isQuickMenuOpen && !_showMoreOptions,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_isQuickMenuOpen) {
          _closeStaffQuickMenu();
          return;
        }
        if (_showMoreOptions) {
          setState(() => _showMoreOptions = false);
          return;
        }
        if (desktopDashboard &&
            _desktopPanelNavigatorKey.currentState?.canPop() == true) {
          _desktopPanelNavigatorKey.currentState?.maybePop();
        }
      },
      child: Scaffold(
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
                          ? _StaffMoreOptionsMenu(
                              group: _assignedGroup,
                              onPanelBack: () =>
                                  setState(() => _showMoreOptions = false),
                              onOpenDestination: _openStaffPanelDestination,
                            )
                          : Column(
                              children: [
                                if (config.posterDisplaySource != null &&
                                    config.posterDisplaySource!.isNotEmpty)
                                  Padding(
                                    padding: EdgeInsets.zero,
                                    child: SizedBox(
                                      width: double.infinity,
                                      height: desktopDashboard ? 280 : 220,
                                      child: SafeImageHelper.buildImage(
                                        source: config.posterDisplaySource,
                                        fit: BoxFit.cover,
                                        placeholder: Container(
                                          color: AppColors.divider,
                                        ),
                                        fallback: Container(
                                          color: AppColors.divider,
                                          child: const Center(
                                            child: Text('School Poster'),
                                          ),
                                        ),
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
                                  ),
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
                                const SizedBox(height: 4),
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
                                SizedBox(
                                  width: double.infinity,
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      0,
                                      16,
                                      0,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const _DashboardSectionTitle(
                                          title: 'Quick Access',
                                          icon: Icons.dashboard_outlined,
                                        ),
                                        const SizedBox(height: 12),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 0),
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
                                      _QuickAction(
                                        icon: Icons.message,
                                        label: l10n.messages,
                                        color: Color(0xFFFF7043),
                                        onTap: () => _pushStaffPage(
                                          context,
                                          (_) => const MessagesPage(
                                            quickAccessTitle: 'Messages',
                                          ),
                                        ),
                                      ),
                                      _QuickAction(
                                        icon: Icons.calendar_month,
                                        label: l10n.calendar,
                                        color: Color(0xFFE53935),
                                        onTap: () => _navigateStaffRoute(
                                          context,
                                          AppRoutes.staffEventCalendar,
                                        ),
                                      ),
                                      _QuickAction(
                                        icon: Icons.dashboard,
                                        label: l10n.dashboardSummary,
                                        color: Color(0xFF1E4D8F),
                                        onTap: () => _navigateStaffRoute(
                                          context,
                                          AppRoutes.staffOverviewDashboard,
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () => _navigateStaffRoute(
                                          context,
                                          AppRoutes.staffWriteMessage,
                                        ),
                                        child: _QuickAction(
                                          icon: Icons.edit,
                                          label: l10n.writeMessage,
                                          color: Color(0xFFBF360C),
                                        ),
                                      ),
                                      _QuickAction(
                                        icon: Icons.assignment,
                                        label: 'Request',
                                        color: Color(0xFFF4B400),
                                        onTap: () => _navigateStaffRoute(
                                          context,
                                          AppRoutes.staffRequest,
                                        ),
                                      ),
                                      _QuickAction(
                                        icon: Icons.fact_check,
                                        label: 'Campaign Survey',
                                        color: Color(0xFF8D6E63),
                                        onTap: () => _navigateStaffRoute(
                                          context,
                                          AppRoutes.staffCampaignSurvey,
                                        ),
                                      ),
                                      _QuickAction(
                                        icon: Icons.assignment_turned_in,
                                        label: l10n.pta,
                                        color: Color(0xFF5E7D1F),
                                        onTap: () => _navigateStaffRoute(
                                          context,
                                          AppRoutes.staffPtm,
                                        ),
                                      ),
                                    ],
                                    onGroupClassBusTap: () =>
                                        _navigateStaffRoute(
                                          context,
                                          AppRoutes.staffGroupsBuses,
                                        ),
                                    onCheckApproveTap: () =>
                                        _navigateStaffRoute(
                                          context,
                                          AppRoutes.staffCheckApprove,
                                        ),
                                    onUniRouteZ2Tap: () => _navigateStaffRoute(
                                      context,
                                      AppRoutes.staffTrackUniRoute,
                                    ),
                                    onSp7Tap: () => _navigateStaffRoute(
                                      context,
                                      AppRoutes.staffTrackSp7,
                                    ),
                                    onTrackTap: () => _navigateStaffRoute(
                                      context,
                                      AppRoutes.staffTrack,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const _DashboardSectionTitle(
                                        title: 'Staff Information',
                                        icon: Icons.person_outline,
                                      ),
                                      const SizedBox(height: 12),
                                      if (_staffLoading)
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
                                      else if (_staffError != null)
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.error_outline,
                                              color: Colors.red,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                _staffError!,
                                                style: GoogleFonts.poppins(
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                            IconButton(
                                              onPressed: _loadStaffInformation,
                                              icon: const Icon(Icons.refresh),
                                              tooltip: 'Retry',
                                            ),
                                          ],
                                        )
                                      else
                                        Row(
                                          children: [
                                            _staffPhoto(),
                                            const SizedBox(width: 14),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    _staffName,
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 15,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color: const Color(
                                                        0xFF222222,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 1),
                                                  Text(
                                                    _staffId,
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w400,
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
                                        child: LayoutBuilder(
                                          builder: (context, constraints) {
                                            return DashboardIconGrid(
                                              crossAxisCount: 3,
                                              compactWeb: desktopDashboard,
                                              maxWebColumns: 7,
                                              mainAxisExtent: 76,
                                              children: [
                                                _InfoChip(
                                                  icon: Icons.info,
                                                  label: 'Staff Info',
                                                  iconColor: Color(0xFF22C8C8),
                                                  onTap: () =>
                                                      Navigator.of(
                                                        context,
                                                      ).pushNamed(
                                                        AppRoutes.staffInfo,
                                                      ),
                                                ),
                                                _InfoChip(
                                                  icon: Icons.beach_access,
                                                  label: 'Apply Leave',
                                                  iconColor: Color(0xFFF57C00),
                                                  onTap: () =>
                                                      Navigator.of(
                                                        context,
                                                      ).pushNamed(
                                                        AppRoutes
                                                            .staffApplyLeave,
                                                      ),
                                                ),
                                                _InfoChip(
                                                  icon: Icons.swipe,
                                                  label: 'Swipe\nAttendance',
                                                  iconColor: Color(0xFF2E7D32),
                                                  onTap: () =>
                                                      Navigator.of(
                                                        context,
                                                      ).pushNamed(
                                                        AppRoutes
                                                            .staffSwipeAttendance,
                                                      ),
                                                ),
                                                _InfoChip(
                                                  icon: Icons.meeting_room,
                                                  label: 'Meeting',
                                                  iconColor: Color(0xFFD32F2F),
                                                  onTap: () =>
                                                      Navigator.of(
                                                        context,
                                                      ).pushNamed(
                                                        AppRoutes.staffMeeting,
                                                      ),
                                                ),
                                                _InfoChip(
                                                  icon: Icons.folder,
                                                  label: 'Staff Resources',
                                                  iconColor: Color(0xFF8D6E63),
                                                  onTap: () =>
                                                      Navigator.of(
                                                        context,
                                                      ).pushNamed(
                                                        AppRoutes
                                                            .staffResources,
                                                      ),
                                                ),
                                                _InfoChip(
                                                  icon: Icons.menu_book,
                                                  label: 'Staff Handbook',
                                                  iconColor: Color(0xFFF4B400),
                                                  onTap: () =>
                                                      _navigateStaffRoute(
                                                        context,
                                                        AppRoutes.staffHandbook,
                                                      ),
                                                ),
                                                _InfoChip(
                                                  icon: Icons.task,
                                                  label: 'To Do Tasks',
                                                  iconColor: Color(0xFF0288D1),
                                                  onTap: () =>
                                                      _navigateStaffRoute(
                                                        context,
                                                        AppRoutes
                                                            .staffTodoTasks,
                                                      ),
                                                ),
                                                _InfoChip(
                                                  icon: Icons.edit_note,
                                                  label: 'Student Diary Edit',
                                                  iconColor: Color(0xFF7B1FA2),
                                                  onTap: () =>
                                                      _navigateStaffRoute(
                                                        context,
                                                        AppRoutes
                                                            .teacherDiarySummary,
                                                        arguments: Group(
                                                          id: 'grade-10-c',
                                                          name: 'Grade 10 C',
                                                          year: '2026-27',
                                                        ),
                                                      ),
                                                ),
                                              ],
                                            );
                                          },
                                        ),
                                      ),
                                      const SizedBox(height: 10),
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
                                              borderRadius:
                                                  BorderRadius.circular(12),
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
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                _assignedClassTitle(),
                                                const SizedBox(height: 6),
                                                LayoutBuilder(
                                                  builder: (context, constraints) {
                                                    return DashboardIconGrid(
                                                      crossAxisCount: 3,
                                                      compactWeb:
                                                          desktopDashboard,
                                                      maxWebColumns: 3,
                                                      mainAxisExtent: 76,
                                                      children: [
                                                        _ClassAction(
                                                          icon: Icons.message,
                                                          label:
                                                              'Write Group\nMessages',
                                                          color: Color(
                                                            0xFF4CAF50,
                                                          ),
                                                          onTap: () =>
                                                              _navigateStaffRoute(
                                                                context,
                                                                AppRoutes
                                                                    .staffWriteGroupMessage,
                                                              ),
                                                        ),
                                                        _ClassAction(
                                                          icon:
                                                              Icons.upload_file,
                                                          label:
                                                              'Upload\nHW,CW',
                                                          color: Color(
                                                            0xFFD32F2F,
                                                          ),
                                                          onTap: () =>
                                                              _navigateStaffRoute(
                                                                context,
                                                                AppRoutes
                                                                    .staffUploadHomework,
                                                              ),
                                                        ),
                                                        GestureDetector(
                                                          onTap: () {
                                                            if (desktopDashboard) {
                                                              setState(
                                                                () =>
                                                                    _showMoreOptions =
                                                                        true,
                                                              );
                                                            } else {
                                                              _navigateStaffRoute(
                                                                context,
                                                                AppRoutes
                                                                    .teacherGroupClassMenu,
                                                                arguments: {
                                                                  'group':
                                                                      _assignedGroup,
                                                                  'viewOnly':
                                                                      false,
                                                                },
                                                              );
                                                            }
                                                          },
                                                          child: const _ClassAction(
                                                            icon: Icons
                                                                .more_horiz,
                                                            label:
                                                                'More Options',
                                                            color: Color(
                                                              0xFF1976D2,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    );
                                                  },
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
                                      LayoutBuilder(
                                        builder: (context, constraints) {
                                          return DashboardIconGrid(
                                            crossAxisCount:
                                                constraints.maxWidth < 600
                                                ? 3
                                                : 5,
                                            compactWeb: desktopDashboard,
                                            maxWebColumns: desktopDashboard
                                                ? 7
                                                : null,
                                            children: [
                                              _SchoolLinkChip(
                                                icon: Icons.language,
                                                label: l10n.website,
                                                color: Color(0xFF4CAF50),
                                                onTap: () =>
                                                    _openWebsite(context),
                                              ),
                                              _SchoolLinkChip(
                                                icon: Icons.school,
                                                label: l10n.schoolHandbook,
                                                color: Color(0xFFFFC107),
                                                onTap: () =>
                                                    _navigateStaffRoute(
                                                      context,
                                                      AppRoutes.staffHandbook,
                                                    ),
                                              ),
                                              _SchoolLinkChip(
                                                icon: Icons.event,
                                                label: l10n.eventsCalendar,
                                                color: Color(0xFFF44336),
                                                onTap: () => _navigateStaffRoute(
                                                  context,
                                                  AppRoutes
                                                      .staffEventsCelebration,
                                                ),
                                              ),
                                              _SchoolLinkChip(
                                                icon:
                                                    Icons.folder_copy_outlined,
                                                label: l10n.schoolResources,
                                                color: Color(0xFF8D6E63),
                                                onTap: () =>
                                                    _navigateStaffRoute(
                                                      context,
                                                      AppRoutes.schoolResources,
                                                    ),
                                              ),
                                              _SchoolLinkChip(
                                                icon: Icons.newspaper,
                                                label: l10n.newsletter,
                                                color: Color(0xFF5C84C3),
                                                onTap: () => _pushStaffPage(
                                                  context,
                                                  (_) => const NewsLetterPage(),
                                                ),
                                              ),
                                              _SchoolLinkChip(
                                                icon: Icons.announcement,
                                                label: l10n.announcement,
                                                color: Color(0xFF43A047),
                                                onTap: () =>
                                                    _navigateStaffRoute(
                                                      context,
                                                      AppRoutes
                                                          .staffAnnouncements,
                                                    ),
                                              ),
                                              _SchoolLinkChip(
                                                icon: Icons.people,
                                                label: l10n.demography,
                                                color: Color(0xFF388E3C),
                                                onTap: () => _pushStaffPage(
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
                                              _SchoolLinkChip(
                                                icon: Icons.facebook,
                                                label: l10n.facebook,
                                                color: Color(0xFF3B5998),
                                                onTap: () => _openSocialUrl(
                                                  context,
                                                  SocialUrlService()
                                                      .getFacebookUrl,
                                                  'Facebook link is not available.',
                                                ),
                                              ),
                                              _SchoolLinkChip(
                                                icon: Icons.ondemand_video,
                                                label: l10n.youtube,
                                                color: Color(0xFFD32F2F),
                                                onTap: () => _openSocialUrl(
                                                  context,
                                                  SocialUrlService()
                                                      .getYoutubeUrl,
                                                  'YouTube link is not available.',
                                                ),
                                              ),
                                              _SchoolLinkChip(
                                                icon: Icons.chat,
                                                label: l10n.whatsapp,
                                                color: Color(0xFF25D366),
                                                onTap: () =>
                                                    _openWhatsapp(context),
                                              ),
                                              _SchoolLinkChip(
                                                icon: Icons.camera_alt,
                                                label: l10n.instagram,
                                                color: Color(0xFFE1306C),
                                                onTap: () => _openSocialUrl(
                                                  context,
                                                  SocialUrlService()
                                                      .getInstagramUrl,
                                                  'Instagram link is not available.',
                                                ),
                                              ),
                                              _SchoolLinkChip(
                                                icon: Icons.library_books,
                                                label: l10n.library,
                                                color: Color(0xFF795548),
                                                onTap: () => _navigateStaffRoute(
                                                  context,
                                                  AppRoutes
                                                      .adminDashboardLibrary,
                                                ),
                                              ),
                                            ],
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                      rightPanel: Navigator(
                        key: _desktopPanelNavigatorKey,
                        onGenerateRoute: (settings) {
                          if (settings.name == Navigator.defaultRouteName) {
                            return MaterialPageRoute<void>(
                              settings: settings,
                              builder: (_) => MainPageSideSeparators(
                                child: DashboardSummaryView(
                                  initialRole: 'staff',
                                  showRoleTabs: false,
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
                  onTap: _closeStaffQuickMenu,
                  child: const ColoredBox(color: Colors.transparent),
                ),
              ),
            if (_isQuickMenuOpen) _buildStaffQuickMenuPopup(),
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
                _toggleStaffQuickMenu();
              } else {
                _navigateStaffRoute(
                  context,
                  AppRoutes.teacherGroupClassMenu,
                  arguments: {'group': _assignedGroup, 'viewOnly': false},
                );
              }
              return;
            }
            onBottomNavigation(index);
          },
        ),
      ),
    );
  }

  Widget _buildStaffQuickMenuPopup() {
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
              key: const ValueKey('staff-quick-menu-popup'),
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
                      child: _StaffQuickMenuAction(
                        icon: Icons.mail_outline,
                        label: 'Messages\nH/W/CW',
                        color: const Color(0xFFFF7043),
                        onTap: () => _openStaffQuickMenuRoute(
                          AppRoutes.staffDashboardMessages,
                        ),
                      ),
                    ),
                    Expanded(
                      child: _StaffQuickMenuAction(
                        icon: Icons.calendar_month_outlined,
                        label: 'Calendar\nEvents/Holidays',
                        color: const Color(0xFFAB1B1B),
                        onTap: () => _openStaffQuickMenuRoute(
                          AppRoutes.staffEventCalendar,
                        ),
                      ),
                    ),
                    Expanded(
                      child: _StaffQuickMenuAction(
                        icon: Icons.pie_chart_outline,
                        label: 'Dashboard\nSummary Info',
                        color: const Color(0xFF123C78),
                        onTap: () => _openStaffQuickMenuRoute(
                          AppRoutes.staffOverviewDashboard,
                        ),
                      ),
                    ),
                    Expanded(
                      child: _StaffQuickMenuAction(
                        icon: Icons.logout_rounded,
                        label: l10n.logout,
                        color: const Color(0xFFE00000),
                        onTap: _logoutFromStaffDashboard,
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
}

const _staffMoreOptions = <_StaffMoreOption>[
  _StaffMoreOption(
    icon: Icons.info_outline,
    label: 'Group Info',
    color: Color(0xFF2563EB),
    route: AppRoutes.teacherEditGroupInfo,
  ),
  _StaffMoreOption(
    icon: Icons.calendar_month,
    label: 'Future Event Calendar',
    color: Color(0xFFF59E0B),
    route: AppRoutes.teacherEditFutureEventCalendar,
  ),
  _StaffMoreOption(
    icon: Icons.assignment,
    label: 'HW Today In Class',
    color: Color(0xFFEF4444),
    route: AppRoutes.teacherEditHomeworkToday,
  ),
  _StaffMoreOption(
    icon: Icons.mail_outline,
    label: 'Group Messages',
    color: Color(0xFF16A34A),
    route: AppRoutes.teacherEditGroupMessages,
  ),
  _StaffMoreOption(
    icon: Icons.groups,
    label: 'Class Demography',
    color: Color(0xFF06B6D4),
    route: AppRoutes.teacherEditClassDemography,
  ),
  _StaffMoreOption(
    icon: Icons.edit,
    label: 'Write Message',
    color: Color(0xFF9333EA),
    route: AppRoutes.teacherEditWriteMessage,
  ),
  _StaffMoreOption(
    icon: Icons.library_books,
    label: 'Class Resources',
    color: Color(0xFF8B5CF6),
    route: AppRoutes.teacherEditClassResources,
  ),
  _StaffMoreOption(
    icon: Icons.photo_camera,
    label: 'Photos News',
    color: Color(0xFFEC4899),
    route: AppRoutes.teacherEditPhotosNews,
  ),
  _StaffMoreOption(
    icon: Icons.schedule,
    label: 'Class Timetable',
    color: Color(0xFF3B82F6),
    route: AppRoutes.teacherEditClassTimetable,
  ),
  _StaffMoreOption(
    icon: Icons.today,
    label: 'Class Planner',
    color: Color(0xFF10B981),
    route: AppRoutes.teacherEditClassPlanner,
  ),
  _StaffMoreOption(
    icon: Icons.videocam,
    label: 'Video Conf',
    color: Color(0xFFDC2626),
    route: AppRoutes.teacherEditVideoConference,
  ),
  _StaffMoreOption(
    icon: Icons.assignment_turned_in,
    label: 'Online Assignment',
    color: Color(0xFFF97316),
    route: AppRoutes.teacherEditOnlineAssignment,
  ),
  _StaffMoreOption(
    icon: Icons.assessment,
    label: 'Online Assessment',
    color: Color(0xFF6366F1),
    route: AppRoutes.teacherEditOnlineAssessment,
  ),
];

class _StaffMoreOption {
  const _StaffMoreOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.route,
  });

  final IconData icon;
  final String label;
  final Color color;
  final String route;
}

class _StaffMoreOptionsMenu extends StatelessWidget {
  const _StaffMoreOptionsMenu({
    required this.group,
    required this.onPanelBack,
    required this.onOpenDestination,
  });

  final Group? group;
  final VoidCallback onPanelBack;
  final void Function(String route, Object? arguments) onOpenDestination;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Back to shortcuts',
              onPressed: onPanelBack,
              icon: const Icon(Icons.arrow_back),
            ),
            Text(
              'More Options',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF222222),
              ),
            ),
          ],
        ),
        if (group != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Text(
              group!.name,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF222222),
              ),
            ),
          ),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = kIsWeb
                ? (constraints.maxWidth / 78).floor().clamp(2, 7).toInt()
                : constraints.maxWidth >= 600
                ? 5
                : constraints.maxWidth >= 360
                ? 4
                : 3;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              itemCount: _staffMoreOptions.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: kIsWeb ? 6 : 10,
                mainAxisSpacing: kIsWeb ? 8 : 10,
                childAspectRatio: kIsWeb ? 0.82 : 0.86,
                mainAxisExtent: kIsWeb ? 88 : 84,
              ),
              itemBuilder: (context, index) {
                final option = _staffMoreOptions[index];
                return _StaffHoverShortcut(
                  color: option.color,
                  child: InkWell(
                    onTap: () {
                      final arguments = <String, Object?>{
                        'group': group,
                        'viewOnly': false,
                      };
                      onOpenDestination(option.route, arguments);
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: option.color,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            option.icon,
                            size: 16,
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        DashboardShortcutLabel(
                          label: option.label,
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
              },
            );
          },
        ),
      ],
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

class _StaffQuickMenuAction extends StatefulWidget {
  const _StaffQuickMenuAction({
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
  State<_StaffQuickMenuAction> createState() => _StaffQuickMenuActionState();
}

class _StaffQuickMenuActionState extends State<_StaffQuickMenuAction> {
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

class _StaffHoverShortcut extends StatelessWidget {
  const _StaffHoverShortcut({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DashboardShortcutHoverTile(color: color, child: child);
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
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
    return _StaffHoverShortcut(
      color: color,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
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

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label.replaceAll('\n', ' '),
      child: _StaffHoverShortcut(
        color: iconColor,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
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
      ),
    );
  }
}

class _ClassAction extends StatelessWidget {
  const _ClassAction({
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
    return _StaffHoverShortcut(
      color: color,
      child: GestureDetector(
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
                fontSize: 11,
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

class _SchoolLinkChip extends StatelessWidget {
  const _SchoolLinkChip({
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
    return _StaffHoverShortcut(
      color: color,
      child: Semantics(
        button: onTap != null,
        label: label.replaceAll('\\n', ' '),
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
      ),
    );
  }
}
