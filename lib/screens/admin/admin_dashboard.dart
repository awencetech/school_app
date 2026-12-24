import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/news_item.dart';
import '../../models/school_info.dart';
import '../../generated/l10n/app_localizations.dart';
import '../../routes/app_router.dart';
import '../../routes/app_route_access_guard.dart';
import '../../routes/app_routes.dart';
import '../../services/dummy_data_service.dart';
import '../../services/school_config_service.dart';
import '../../services/social_url_service.dart';
import '../../services/app_state.dart';
import '../../services/user_menu_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/safe_image_helper.dart';
import '../../widgets/admin_bottom_nav.dart';
import '../../widgets/adaptive_role_shell.dart';
import '../../widgets/cards/important_news_marquee.dart';
import '../../widgets/dashboard_extra_quick_access.dart';
import '../../widgets/dashboard_icon_grid.dart';
import '../../widgets/dashboard_summary_view.dart';
import '../../widgets/help_menu_screen.dart';
import '../../widgets/logout_confirmation_dialog.dart';
import '../../widgets/main_page_side_separators.dart';
import '../../widgets/user_action_menu.dart';
import '../support/support_screen.dart';

/// Admin dashboard page matching the requested layout.
class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedBottomIndex = 0;
  bool _isQuickMenuOpen = false;
  final GlobalKey<NavigatorState> _desktopRightNavigatorKey =
      GlobalKey<NavigatorState>();

  void _closeQuickMenu() {
    if (_isQuickMenuOpen) setState(() => _isQuickMenuOpen = false);
  }

  void _toggleQuickMenu() {
    context.read<UserMenuState>().close();
    setState(() => _isQuickMenuOpen = !_isQuickMenuOpen);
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
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(unavailableMessage)));
      }
      return;
    }
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
        context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Unable to open the link.')));
    }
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
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(unavailableMessage)));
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
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('WhatsApp link is not available.')),
          );
        }
        return;
      }
      final text = (config['text'] ?? '').trim();
      final uri = Uri.parse(
        'https://wa.me/$phone${text.isEmpty ? '' : '?text=${Uri.encodeComponent(text)}'}',
      );
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
          context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to open WhatsApp.')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('WhatsApp link is not available.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dashboardHeaderName = context
        .watch<SchoolConfigService>()
        .dashboardHeaderDisplayName;
    final webLayout = kIsWeb;
    final desktopWeb = kIsWeb && RoleDesktopMode.isDesktop(context);
    final splitDesktopDashboard =
        desktopWeb && MediaQuery.sizeOf(context).width >= 1100;
    final desktopDashboard =
        kIsWeb &&
        RoleDesktopMode.isEnabled(context) &&
        RoleDesktopMode.isDesktop(context) &&
        MediaQuery.sizeOf(context).width >= 1100;
    final sectionTitleStyle = GoogleFonts.poppins(
      fontSize: webLayout ? 19 : 16,
      fontWeight: FontWeight.w600,
      color: const Color(0xFF222222),
    );
    if (splitDesktopDashboard) {
      return _buildDesktopDashboard();
    }
    return PopScope(
      canPop: !context.watch<UserMenuState>().isOpen && !_isQuickMenuOpen,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          if (context.read<UserMenuState>().isOpen) {
            context.read<UserMenuState>().close();
          } else if (_isQuickMenuOpen) {
            _closeQuickMenu();
          }
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.white,
        appBar: AppBar(
          backgroundColor: desktopWeb
              ? const Color(0xFF303C5C)
              : AppColors.topBar,
          foregroundColor: desktopWeb ? Colors.white : null,
          toolbarHeight: desktopWeb ? 50 : null,
          centerTitle: true,
          title: Text(
            dashboardHeaderName,
            style: desktopWeb
                ? GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                  )
                : AppTextStyles.appTitle,
          ),
          actions: desktopWeb ? _buildDesktopHeaderActions() : null,
          automaticallyImplyLeading: false,
        ),
        body: LayoutBuilder(
          builder: (context, _) {
            final dashboardContent = Stack(
              children: [
                // Main body content
                MainPageSideSeparators(
                  child: _selectedBottomIndex == 2
                      ? const HelpMenuScreen()
                      : _selectedBottomIndex == 3
                      ? const SupportScreen()
                      : FutureBuilder<SchoolInfo>(
                          future: DummyDataService.getSchoolInfo(),
                          builder: (context, _) {
                            final config = context.watch<SchoolConfigService>();
                            final schoolName = config.schoolName.trim().isEmpty
                                ? 'MMHSS'
                                : config.schoolName.trim();
                            final welcomeText = config.welcome.isNotEmpty
                                ? config.welcome
                                : 'Welcome ${context.watch<AppState>().currentUserId ?? 'Admin'}';

                            final schoolContent = SingleChildScrollView(
                              padding: EdgeInsets.fromLTRB(
                                0,
                                desktopWeb
                                    ? 18
                                    : webLayout
                                    ? 12
                                    : 0,
                                0,
                                webLayout ? 28 : 16,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Padding(
                                    padding: EdgeInsets.only(
                                      bottom: webLayout ? 16 : 12,
                                    ),
                                    child: SizedBox(
                                      width: double.infinity,
                                      height: webLayout ? 200 : 220,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.zero,
                                        child: SafeImageHelper.buildImage(
                                          source: config.posterDisplaySource,
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                          height: double.infinity,
                                          placeholder: Container(
                                            color: const Color(0xFF1AA596),
                                          ),
                                          fallback: Container(
                                            width: double.infinity,
                                            height: double.infinity,
                                            color: const Color(0xFF1AA596),
                                            alignment: Alignment.center,
                                            child: Text(
                                              'School Poster\\n(W-1920 x H-1080)',
                                              textAlign: TextAlign.center,
                                              style: GoogleFonts.poppins(
                                                fontSize: webLayout ? 24 : 22,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.primaryText,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    schoolName,
                                    textAlign: TextAlign.center,
                                    style: webLayout
                                        ? GoogleFonts.poppins(
                                            fontSize: 24,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.primaryText,
                                          )
                                        : AppTextStyles.sectionTitle,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    welcomeText,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.poppins(
                                      fontSize: webLayout ? 15 : 14,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.secondaryText,
                                    ),
                                  ),
                                  SizedBox(height: webLayout ? 18 : 12),
                                  Padding(
                                    padding: EdgeInsets.zero,
                                    child: ImportantNewsMarquee(
                                      items: config.runningItems
                                          .map(
                                            (t) => NewsItem(
                                              title: t,
                                              description: '',
                                            ),
                                          )
                                          .toList(),
                                      height: webLayout ? 38 : 30,
                                      horizontalPadding: 0,
                                      seamlessLoop: true,
                                    ),
                                  ),
                                  SizedBox(height: webLayout ? 22 : 16),
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      0,
                                      16,
                                      0,
                                    ),
                                    child: Text(
                                      l10n.quickAccess,
                                      style: sectionTitleStyle,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      2,
                                      16,
                                      0,
                                    ),
                                    child: Text(
                                      l10n.quickAccessDescription,
                                      style: GoogleFonts.poppins(
                                        fontSize: webLayout ? 13 : 11,
                                        fontWeight: FontWeight.w400,
                                        color: const Color(0xFF666666),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: webLayout ? 14 : 8),
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      0,
                                      16,
                                      0,
                                    ),
                                    child: DashboardExtraQuickAccess(
                                      crossAxisCount: desktopDashboard ? 7 : 8,
                                      mainAxisExtent: desktopDashboard
                                          ? 80
                                          : 72,
                                      compactAdminGrid: true,
                                      compactWeb: desktopDashboard,
                                      appBarTitle: l10n.quickAccess,
                                      leadingItems: [
                                        _QuickAction(
                                          icon: Icons.message,
                                          label: l10n.messages,
                                          color: const Color(0xFFFF7043),
                                          onTap: () =>
                                              Navigator.of(context).pushNamed(
                                                AppRoutes.adminQuickMessages,
                                              ),
                                        ),
                                        _QuickAction(
                                          icon: Icons.calendar_month,
                                          label: l10n.calendar,
                                          color: const Color(0xFFE53935),
                                          onTap: () =>
                                              Navigator.of(context).pushNamed(
                                                AppRoutes.adminQuickCalendar,
                                              ),
                                        ),
                                        _QuickAction(
                                          icon: Icons.dashboard,
                                          label: l10n.dashboardSummary,
                                          color: const Color(0xFF1E4D8F),
                                          onTap: () =>
                                              Navigator.of(context).pushNamed(
                                                AppRoutes
                                                    .adminQuickDashboardSummary,
                                              ),
                                        ),
                                        _QuickAction(
                                          icon: Icons.edit,
                                          label: l10n.writeMessage,
                                          color: const Color(0xFFBF360C),
                                          onTap: () =>
                                              Navigator.of(context).pushNamed(
                                                AppRoutes
                                                    .adminQuickWriteMessage,
                                              ),
                                        ),
                                        _QuickAction(
                                          icon: Icons.assignment_turned_in,
                                          label: l10n.pta,
                                          color: const Color(0xFF5E7D1F),
                                          onTap: () => Navigator.of(
                                            context,
                                          ).pushNamed(AppRoutes.adminQuickPtm),
                                        ),
                                      ],
                                      onGroupClassBusTap: () =>
                                          Navigator.of(context).pushNamed(
                                            AppRoutes.adminQuickGroupsClassBus,
                                          ),
                                      onCheckApproveTap: () =>
                                          Navigator.of(context).pushNamed(
                                            AppRoutes.adminQuickCheckApproval,
                                          ),
                                      onUniRouteZ2Tap: () =>
                                          Navigator.of(context).pushNamed(
                                            AppRoutes.adminQuickTrackUniRoute,
                                          ),
                                      onSp7Tap: () => Navigator.of(
                                        context,
                                      ).pushNamed(AppRoutes.adminQuickTrackSp),
                                      onTrackTap: () => Navigator.of(
                                        context,
                                      ).pushNamed(AppRoutes.adminQuickTrack),
                                    ),
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 8),
                                    child: Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: Color(0xFFE0E0E0),
                                    ),
                                  ),
                                  SizedBox(height: webLayout ? 20 : 18),
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      0,
                                      16,
                                      0,
                                    ),
                                    child: Text(
                                      l10n.knowYourSchool,
                                      style: sectionTitleStyle,
                                    ),
                                  ),
                                  SizedBox(height: webLayout ? 14 : 10),
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      0,
                                      16,
                                      0,
                                    ),
                                    child: DashboardIconGrid(
                                      compactWeb: desktopDashboard,
                                      crossAxisCount: desktopDashboard ? 7 : 5,
                                      maxWebColumns: 5,
                                      rowSpacing: 4,
                                      mainAxisExtent: desktopDashboard
                                          ? 80
                                          : 72,
                                      children: [
                                        _SchoolLinkChip(
                                          icon: Icons.language,
                                          label: l10n.website,
                                          color: Color(0xFF4CAF50),
                                          onTap: () => _openUrl(
                                            context,
                                            context
                                                .read<SchoolConfigService>()
                                                .websiteUrl,
                                            'School website link is not available.',
                                          ),
                                        ),
                                        _SchoolLinkChip(
                                          icon: Icons.school,
                                          label: l10n.schoolHandbook,
                                          color: Color(0xFFFFC107),
                                          onTap: () =>
                                              Navigator.of(context).pushNamed(
                                                AppRoutes
                                                    .adminKnowYourSchoolSchoolHandbookEdit,
                                              ),
                                        ),
                                        _SchoolLinkChip(
                                          icon: Icons.event,
                                          label: l10n.eventsCalendar,
                                          color: Color(0xFFF44336),
                                          onTap: () =>
                                              Navigator.of(context).pushNamed(
                                                AppRoutes.adminQuickCalendar,
                                              ),
                                        ),
                                        _SchoolLinkChip(
                                          icon: Icons.folder_copy,
                                          label: l10n.schoolResources,
                                          color: Color(0xFF8D6E63),
                                          onTap: () =>
                                              Navigator.of(context).pushNamed(
                                                AppRoutes
                                                    .adminKnowYourSchoolSchoolResourcesEdit,
                                              ),
                                        ),
                                        _SchoolLinkChip(
                                          icon: Icons.newspaper,
                                          label: l10n.newsletter,
                                          color: Color(0xFF5C84C3),
                                          onTap: () =>
                                              Navigator.of(context).pushNamed(
                                                AppRoutes
                                                    .adminDashboardNewsletter,
                                              ),
                                        ),
                                        _SchoolLinkChip(
                                          icon: Icons.announcement,
                                          label: 'Announce',
                                          color: Color(0xFF43A047),
                                          labelFontSize: 8,
                                          maxLabelLines: 2,
                                          onTap: () =>
                                              Navigator.of(context).pushNamed(
                                                AppRoutes
                                                    .adminKnowYourSchoolAnnouncementEdit,
                                              ),
                                        ),
                                        _SchoolLinkChip(
                                          icon: Icons.people,
                                          label: l10n.demography,
                                          color: Color(0xFF388E3C),
                                          onTap: () =>
                                              Navigator.of(context).pushNamed(
                                                AppRoutes
                                                    .adminDashboardDemography,
                                              ),
                                        ),
                                        _SchoolLinkChip(
                                          icon: Icons.facebook,
                                          label: l10n.facebook,
                                          color: Color(0xFF3B5998),
                                          onTap: () => _openSocialUrl(
                                            context,
                                            SocialUrlService().getFacebookUrl,
                                            'Facebook link is not available.',
                                          ),
                                        ),
                                        _SchoolLinkChip(
                                          icon: Icons.ondemand_video,
                                          label: l10n.youtube,
                                          color: Color(0xFFD32F2F),
                                          onTap: () => _openSocialUrl(
                                            context,
                                            SocialUrlService().getYoutubeUrl,
                                            'YouTube link is not available.',
                                          ),
                                        ),
                                        _SchoolLinkChip(
                                          icon: Icons.chat,
                                          label: l10n.whatsapp,
                                          color: Color(0xFF25D366),
                                          onTap: () => _openWhatsapp(context),
                                        ),
                                        _SchoolLinkChip(
                                          icon: Icons.camera_alt,
                                          label: l10n.instagram,
                                          color: Color(0xFFE1306C),
                                          onTap: () => _openSocialUrl(
                                            context,
                                            SocialUrlService().getInstagramUrl,
                                            'Instagram link is not available.',
                                          ),
                                        ),
                                        _SchoolLinkChip(
                                          icon: Icons.library_books,
                                          label: l10n.library,
                                          color: Color(0xFF795548),
                                          onTap: () =>
                                              Navigator.of(context).pushNamed(
                                                AppRoutes
                                                    .adminKnowYourSchoolLibraryEdit,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 8),
                                    child: Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: Color(0xFFE0E0E0),
                                    ),
                                  ),
                                  SizedBox(height: webLayout ? 20 : 18),
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      0,
                                      16,
                                      0,
                                    ),
                                    child: Text(
                                      webLayout
                                          ? l10n.otherMenu
                                          : 'Other Options',
                                      style: sectionTitleStyle,
                                    ),
                                  ),
                                  SizedBox(height: webLayout ? 14 : 10),
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      0,
                                      16,
                                      0,
                                    ),
                                    child: DashboardIconGrid(
                                      maxWebColumns: 5,
                                      rowSpacing: 4,
                                      mainAxisExtent: desktopDashboard
                                          ? 80
                                          : 72,
                                      children: [
                                        _QuickAction(
                                          icon: Icons.menu,
                                          label: l10n.otherMenu,
                                          color: Color(0xFFB91C1C),
                                          onTap: () {
                                            Navigator.of(context).pushNamed(
                                              AppRoutes.adminOtherOptions,
                                            );
                                          },
                                        ),
                                        _QuickAction(
                                          icon: Icons.group,
                                          label: l10n.listStudents,
                                          color: Color(0xFFF59E0B),
                                          onTap: () {
                                            Navigator.of(context).pushNamed(
                                              AppRoutes.adminListStudents,
                                            );
                                          },
                                        ),
                                        _QuickAction(
                                          icon: Icons.person,
                                          label: l10n.listTeachers,
                                          color: Color(0xFFF43F5E),
                                          onTap: () {
                                            Navigator.of(context).pushNamed(
                                              AppRoutes.adminListTeachers,
                                            );
                                          },
                                        ),
                                        _QuickAction(
                                          icon: Icons.class_,
                                          label: l10n.listClasses,
                                          color: Color(0xFF16A34A),
                                          onTap: () {
                                            Navigator.of(context).pushNamed(
                                              AppRoutes.adminListClasses,
                                            );
                                          },
                                        ),
                                        _QuickAction(
                                          icon: Icons.group_work,
                                          label: l10n.listOtherGroups,
                                          color: Color(0xFF7C3AED),
                                          onTap: () {
                                            Navigator.of(context).pushNamed(
                                              AppRoutes.adminOtherGroups,
                                            );
                                          },
                                        ),
                                        _QuickAction(
                                          icon: Icons.edit,
                                          label: l10n.write,
                                          color: Color(0xFFF97316),
                                          onTap: () {
                                            Navigator.of(
                                              context,
                                            ).pushNamed(AppRoutes.adminWrite);
                                          },
                                        ),
                                        _QuickAction(
                                          icon: Icons.newspaper,
                                          label: l10n.schoolNews,
                                          color: Color(0xFF3B82F6),
                                          onTap: () {
                                            Navigator.of(context).pushNamed(
                                              AppRoutes.adminSchoolNews,
                                            );
                                          },
                                        ),
                                        _QuickAction(
                                          icon: Icons.medical_services,
                                          label: l10n.medicalEventList,
                                          color: Color(0xFF92400E),
                                          onTap: () {
                                            Navigator.of(context).pushNamed(
                                              AppRoutes.adminMedicalEventList,
                                            );
                                          },
                                        ),
                                        _QuickAction(
                                          icon: Icons.location_on,
                                          label: l10n.trackBusGps,
                                          color: Color(0xFF0EA5E9),
                                          onTap: () {
                                            Navigator.of(context).pushNamed(
                                              AppRoutes.adminTrackBusGps,
                                            );
                                          },
                                        ),
                                        _QuickAction(
                                          icon: Icons.badge,
                                          label: l10n.employeeAttendance,
                                          color: Color(0xFF2563EB),
                                          onTap: () {
                                            Navigator.of(context).pushNamed(
                                              AppRoutes.adminEmployeeAttendance,
                                            );
                                          },
                                        ),
                                        _QuickAction(
                                          icon: Icons.approval,
                                          label: l10n.employeeLeaveApproval,
                                          color: Color(0xFF16A34A),
                                          onTap: () {
                                            Navigator.of(context).pushNamed(
                                              AppRoutes.adminEmpLeaveApproval,
                                            );
                                          },
                                        ),
                                        _QuickAction(
                                          icon: Icons.people_alt,
                                          label: l10n.oneOnOne,
                                          color: Color(0xFF4F46E5),
                                          onTap: () {
                                            Navigator.of(context).pushNamed(
                                              AppRoutes.adminOneOnOne,
                                            );
                                          },
                                        ),
                                        _QuickAction(
                                          icon: Icons.door_front_door,
                                          label: 'Gate\nRegister',
                                          color: Color(0xFF10B981),
                                          onTap: () {
                                            Navigator.of(context).pushNamed(
                                              AppRoutes.adminGateRegister,
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 8),
                                    child: Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: Color(0xFFE0E0E0),
                                    ),
                                  ),
                                ],
                              ),
                            );
                            return schoolContent;
                          },
                        ),
                ),

                // Transparent overlay to close menu when tapping outside
                if (context.watch<UserMenuState>().isOpen)
                  Positioned.fill(
                    child: GestureDetector(
                      onTap: () => context.read<UserMenuState>().close(),
                      child: Container(color: Colors.transparent),
                    ),
                  ),

                // User action menu (appears above the navigation bar)
                if (context.watch<UserMenuState>().isOpen)
                  UserActionMenu(
                    onProfileTap: () async {
                      context.read<UserMenuState>().close();
                      if (!mounted) return;
                      await Navigator.of(
                        context,
                      ).pushNamed(AppRoutes.adminUserProfile);
                    },
                    onPasswordTap: () async {
                      context.read<UserMenuState>().close();
                      if (!mounted) return;
                      await Navigator.of(
                        context,
                      ).pushNamed(AppRoutes.adminChangePassword);
                    },
                  ),
                if (_isQuickMenuOpen)
                  Positioned.fill(
                    child: GestureDetector(
                      onTap: _closeQuickMenu,
                      child: const ColoredBox(color: Colors.transparent),
                    ),
                  ),
                if (_isQuickMenuOpen) _buildQuickMenuPopup(),
              ],
            );
            return dashboardContent;
          },
        ),
        bottomNavigationBar: AdminBottomNavigationBar(
          desktopDashboard:
              kIsWeb &&
              RoleDesktopMode.isDesktop(context) &&
              MediaQuery.sizeOf(context).width >= 1100 &&
              !RoleDesktopMode.isEnabled(context),
          quickMenuEnabled: true,
          currentIndex: _isQuickMenuOpen ? 4 : _selectedBottomIndex,
          onBeforeUserMenuToggle: _closeQuickMenu,
          onItemSelected: (index) async {
            switch (index) {
              case 0:
                _closeQuickMenu();
                final rightNavigator = _desktopRightNavigatorKey.currentState;
                if (rightNavigator?.canPop() == true) {
                  rightNavigator!.popUntil((route) => route.isFirst);
                } else {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    AppRoutes.adminDashboard,
                    (route) => false,
                  );
                }
                break;
              case 4:
                _toggleQuickMenu();
                break;
              case 2:
                _closeQuickMenu();
                setState(() => _selectedBottomIndex = 2);
                break;
              case 3:
                _closeQuickMenu();
                setState(() => _selectedBottomIndex = 3);
                break;
            }
          },
        ),
      ),
    );
  }

  Widget _buildDesktopDashboard() {
    final userMenuState = context.watch<UserMenuState>();
    return PopScope(
      canPop: !userMenuState.isOpen && !_isQuickMenuOpen,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          if (context.read<UserMenuState>().isOpen) {
            context.read<UserMenuState>().close();
          } else if (_isQuickMenuOpen) {
            _closeQuickMenu();
          }
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F6FA),
        body: Column(
          children: [
            _buildDesktopHeader(),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            key: const ValueKey('admin-dashboard-sidebar'),
                            width: constraints.maxWidth * 0.32,
                            child: _buildDesktopSidebar(),
                          ),
                          const VerticalDivider(
                            width: 1,
                            thickness: 1,
                            color: Color(0xFFE2E7EF),
                          ),
                          Expanded(
                            child: KeyedSubtree(
                              key: const ValueKey('admin-dashboard-content'),
                              child: MainPageSideSeparators(
                                enabled:
                                    _selectedBottomIndex == 2 ||
                                    _selectedBottomIndex == 3,
                                child: _selectedBottomIndex == 2
                                    ? const HelpMenuScreen()
                                    : _selectedBottomIndex == 3
                                    ? const SupportScreen()
                                    : _buildDesktopRightPanel(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (userMenuState.isOpen)
                        Positioned.fill(
                          child: GestureDetector(
                            onTap: userMenuState.close,
                            child: const ColoredBox(color: Colors.transparent),
                          ),
                        ),
                      if (userMenuState.isOpen)
                        UserActionMenu(
                          onProfileTap: () async {
                            userMenuState.close();
                            if (!mounted) return;
                            await Navigator.of(
                              context,
                            ).pushNamed(AppRoutes.adminUserProfile);
                          },
                          onPasswordTap: () async {
                            userMenuState.close();
                            if (!mounted) return;
                            await Navigator.of(
                              context,
                            ).pushNamed(AppRoutes.adminChangePassword);
                          },
                        ),
                      if (_isQuickMenuOpen)
                        Positioned.fill(
                          child: GestureDetector(
                            onTap: _closeQuickMenu,
                            child: const ColoredBox(color: Colors.transparent),
                          ),
                        ),
                      if (_isQuickMenuOpen) _buildQuickMenuPopup(),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
        bottomNavigationBar: AdminBottomNavigationBar(
          key: const ValueKey('admin-dashboard-footer'),
          desktopDashboard: true,
          quickMenuEnabled: true,
          currentIndex: _isQuickMenuOpen ? 4 : _selectedBottomIndex,
          onBeforeUserMenuToggle: _closeQuickMenu,
          onItemSelected: (index) {
            switch (index) {
              case 0:
                _closeQuickMenu();
                final rightNavigator = _desktopRightNavigatorKey.currentState;
                if (rightNavigator?.canPop() == true) {
                  rightNavigator!.popUntil((route) => route.isFirst);
                } else {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    AppRoutes.adminDashboard,
                    (route) => false,
                  );
                }
                break;
              case 4:
                _toggleQuickMenu();
                break;
              case 2:
              case 3:
                _closeQuickMenu();
                setState(() => _selectedBottomIndex = index);
                break;
            }
          },
        ),
      ),
    );
  }

  Widget _buildDesktopHeader() {
    final headerName = context
        .watch<SchoolConfigService>()
        .dashboardHeaderDisplayName;
    return SizedBox(
      key: const ValueKey('admin-dashboard-header'),
      width: double.infinity,
      height: 56,
      child: ColoredBox(
        color: const Color(0xFF303C5C),
        child: Stack(
          alignment: Alignment.center,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: Text(
                headerName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Positioned(
              right: 20,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: _buildDesktopHeaderActions(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildDesktopHeaderActions() => [
    TextButton(
      onPressed: _logoutFromAdminDashboard,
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
  ];

  Widget _buildQuickMenuPopup() {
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
              key: const ValueKey('admin-quick-menu-popup'),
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
                      child: _AdminQuickMenuAction(
                        icon: Icons.mail_outline,
                        label: 'Messages\nH/W/CW',
                        color: const Color(0xFFFF7043),
                        onTap: () =>
                            _openQuickMenuRoute(AppRoutes.adminQuickMessages),
                      ),
                    ),
                    Expanded(
                      child: _AdminQuickMenuAction(
                        icon: Icons.calendar_month_outlined,
                        label: 'Calendar\nEvents/Holidays',
                        color: const Color(0xFFAB1B1B),
                        onTap: () =>
                            _openQuickMenuRoute(AppRoutes.adminQuickCalendar),
                      ),
                    ),
                    Expanded(
                      child: _AdminQuickMenuAction(
                        icon: Icons.pie_chart_outline,
                        label: 'Dashboard\nSummary Info',
                        color: const Color(0xFF123C78),
                        onTap: () => _openQuickMenuRoute(
                          AppRoutes.adminQuickDashboardSummary,
                        ),
                      ),
                    ),
                    Expanded(
                      child: _AdminQuickMenuAction(
                        icon: Icons.logout_rounded,
                        label: l10n.logout,
                        color: const Color(0xFFE00000),
                        onTap: _logoutFromAdminDashboard,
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

  void _openQuickMenuRoute(String route) {
    _closeQuickMenu();
    Navigator.of(context).pushNamed(route);
  }

  void _openDesktopDestination(String route) {
    final navigator = _desktopRightNavigatorKey.currentState;
    if (navigator != null) {
      navigator.pushNamed<void>(route);
      return;
    }
    Navigator.of(context).pushNamed<void>(route);
  }

  Future<void> _logoutFromAdminDashboard() async {
    context.read<UserMenuState>().close();
    _closeQuickMenu();
    if (!mounted) return;
    await confirmAndLogout(
      context,
      onBeforeLogout: () {
        if (mounted && _selectedBottomIndex != 0) {
          setState(() => _selectedBottomIndex = 0);
        }
      },
    );
  }

  Widget _buildDesktopSidebar() {
    final config = context.watch<SchoolConfigService>();
    final l10n = AppLocalizations.of(context);
    final schoolName = config.schoolName.trim().isEmpty
        ? 'MMHSS'
        : config.schoolName.trim();
    final welcomeText = config.welcome.trim().isEmpty
        ? 'Welcome to $schoolName'
        : config.welcome.trim();
    final bannerSource = config.bannerBase64?.trim().isNotEmpty == true
        ? config.bannerBase64
        : config.posterDisplaySource;

    _QuickAction action({
      required IconData icon,
      required String label,
      required Color color,
      required VoidCallback onTap,
    }) {
      return _QuickAction(
        icon: icon,
        label: label,
        color: color,
        onTap: onTap,
        desktopCard: true,
      );
    }

    Widget schoolLink({
      required IconData icon,
      required String label,
      required Color color,
      required VoidCallback onTap,
    }) {
      return _DashboardShortcutTile(
        color: color,
        child: _SchoolLinkChip(
          icon: icon,
          label: label,
          color: color,
          onTap: onTap,
        ),
      );
    }

    VoidCallback navigate(String route) =>
        () => _openDesktopDestination(route);

    final quickOptions = <Widget>[
      action(
        icon: Icons.message,
        label: l10n.messages,
        color: const Color(0xFFFF7043),
        onTap: navigate(AppRoutes.adminQuickMessages),
      ),
      action(
        icon: Icons.calendar_month,
        label: l10n.calendar,
        color: const Color(0xFFE53935),
        onTap: navigate(AppRoutes.adminQuickCalendar),
      ),
      action(
        icon: Icons.dashboard,
        label: l10n.dashboardSummary,
        color: const Color(0xFF1E4D8F),
        onTap: navigate(AppRoutes.adminQuickDashboardSummary),
      ),
      action(
        icon: Icons.edit,
        label: l10n.writeMessage,
        color: const Color(0xFFBF360C),
        onTap: navigate(AppRoutes.adminQuickWriteMessage),
      ),
      action(
        icon: Icons.assignment_turned_in_outlined,
        label: l10n.pta,
        color: const Color(0xFF5E7D1F),
        onTap: navigate(AppRoutes.adminQuickPtm),
      ),
    ];

    final studentActions = <Widget>[
      action(
        icon: Icons.group,
        label: l10n.listStudents,
        color: const Color(0xFFF59E0B),
        onTap: navigate(AppRoutes.adminListStudents),
      ),
      action(
        icon: Icons.manage_accounts_outlined,
        label: 'Student Management',
        color: const Color(0xFF0F766E),
        onTap: navigate(AppRoutes.adminStudentOptions),
      ),
      action(
        icon: Icons.class_,
        label: l10n.listClasses,
        color: const Color(0xFF16A34A),
        onTap: navigate(AppRoutes.adminListClasses),
      ),
      action(
        icon: Icons.group_work,
        label: l10n.listOtherGroups,
        color: const Color(0xFF7C3AED),
        onTap: navigate(AppRoutes.adminOtherGroups),
      ),
    ];

    final staffActions = <Widget>[
      action(
        icon: Icons.person,
        label: l10n.listTeachers,
        color: const Color(0xFFF43F5E),
        onTap: navigate(AppRoutes.adminListTeachers),
      ),
      action(
        icon: Icons.folder_shared_outlined,
        label: 'Staff Resources',
        color: const Color(0xFF8D6E63),
        onTap: navigate(AppRoutes.adminOtherStaffResource),
      ),
      action(
        icon: Icons.badge,
        label: l10n.employeeAttendance,
        color: const Color(0xFF2563EB),
        onTap: navigate(AppRoutes.adminEmployeeAttendance),
      ),
      action(
        icon: Icons.approval,
        label: l10n.employeeLeaveApproval,
        color: const Color(0xFF16A34A),
        onTap: navigate(AppRoutes.adminEmpLeaveApproval),
      ),
      action(
        icon: Icons.people_alt,
        label: l10n.oneOnOne,
        color: const Color(0xFF4F46E5),
        onTap: navigate(AppRoutes.adminOneOnOne),
      ),
    ];

    final knowYourSchoolItems = <Widget>[
      schoolLink(
        icon: Icons.language,
        label: l10n.website,
        color: const Color(0xFF4CAF50),
        onTap: () => _openUrl(
          context,
          context.read<SchoolConfigService>().websiteUrl,
          'School website link is not available.',
        ),
      ),
      schoolLink(
        icon: Icons.school,
        label: l10n.schoolHandbook,
        color: const Color(0xFFFFC107),
        onTap: navigate(AppRoutes.adminKnowYourSchoolSchoolHandbookEdit),
      ),
      schoolLink(
        icon: Icons.event,
        label: l10n.eventsCalendar,
        color: const Color(0xFFF44336),
        onTap: navigate(AppRoutes.adminQuickCalendar),
      ),
      schoolLink(
        icon: Icons.folder_copy,
        label: l10n.schoolResources,
        color: const Color(0xFF8D6E63),
        onTap: navigate(AppRoutes.adminKnowYourSchoolSchoolResourcesEdit),
      ),
      schoolLink(
        icon: Icons.newspaper,
        label: l10n.newsletter,
        color: const Color(0xFF5C84C3),
        onTap: navigate(AppRoutes.adminDashboardNewsletter),
      ),
      schoolLink(
        icon: Icons.announcement,
        label: 'Announce',
        color: const Color(0xFF43A047),
        onTap: navigate(AppRoutes.adminKnowYourSchoolAnnouncementEdit),
      ),
      schoolLink(
        icon: Icons.people,
        label: l10n.demography,
        color: const Color(0xFF388E3C),
        onTap: navigate(AppRoutes.adminDashboardDemography),
      ),
      schoolLink(
        icon: Icons.facebook,
        label: l10n.facebook,
        color: const Color(0xFF3B5998),
        onTap: () => _openSocialUrl(
          context,
          SocialUrlService().getFacebookUrl,
          'Facebook link is not available.',
        ),
      ),
      schoolLink(
        icon: Icons.ondemand_video,
        label: l10n.youtube,
        color: const Color(0xFFD32F2F),
        onTap: () => _openSocialUrl(
          context,
          SocialUrlService().getYoutubeUrl,
          'YouTube link is not available.',
        ),
      ),
      schoolLink(
        icon: Icons.chat,
        label: l10n.whatsapp,
        color: const Color(0xFF25D366),
        onTap: () => _openWhatsapp(context),
      ),
      schoolLink(
        icon: Icons.camera_alt,
        label: l10n.instagram,
        color: const Color(0xFFE1306C),
        onTap: () => _openSocialUrl(
          context,
          SocialUrlService().getInstagramUrl,
          'Instagram link is not available.',
        ),
      ),
      schoolLink(
        icon: Icons.library_books,
        label: l10n.library,
        color: const Color(0xFF795548),
        onTap: navigate(AppRoutes.adminKnowYourSchoolLibraryEdit),
      ),
    ];

    final otherMenuItems = <Widget>[
      action(
        icon: Icons.menu,
        label: l10n.otherMenu,
        color: const Color(0xFFB91C1C),
        onTap: navigate(AppRoutes.adminOtherOptions),
      ),
      ...studentActions,
      ...staffActions,
      action(
        icon: Icons.edit,
        label: l10n.write,
        color: const Color(0xFFF97316),
        onTap: navigate(AppRoutes.adminWrite),
      ),
      action(
        icon: Icons.newspaper,
        label: l10n.schoolNews,
        color: const Color(0xFF3B82F6),
        onTap: navigate(AppRoutes.adminSchoolNews),
      ),
      action(
        icon: Icons.medical_services,
        label: l10n.medicalEventList,
        color: const Color(0xFF92400E),
        onTap: navigate(AppRoutes.adminMedicalEventList),
      ),
      action(
        icon: Icons.location_on,
        label: l10n.trackBusGps,
        color: const Color(0xFF0EA5E9),
        onTap: navigate(AppRoutes.adminTrackBusGps),
      ),
      action(
        icon: Icons.door_front_door,
        label: 'Gate\nRegister',
        color: const Color(0xFF10B981),
        onTap: navigate(AppRoutes.adminGateRegister),
      ),
    ];

    final dailyShortcuts = <Widget>[
      action(
        icon: Icons.directions_bus,
        label: l10n.groupsClassBus,
        color: const Color(0xFFE85D4A),
        onTap: navigate(AppRoutes.adminQuickGroupsClassBus),
      ),
      action(
        icon: Icons.fact_check,
        label: l10n.checkApprove,
        color: const Color(0xFFD9C900),
        onTap: navigate(AppRoutes.adminQuickCheckApproval),
      ),
      action(
        icon: Icons.directions_bus,
        label: l10n.trackUniRoute,
        color: const Color(0xFF2376A9),
        onTap: navigate(AppRoutes.adminQuickTrackUniRoute),
      ),
      action(
        icon: Icons.directions_bus,
        label: l10n.track57,
        color: const Color(0xFF2376A9),
        onTap: navigate(AppRoutes.adminQuickTrackSp),
      ),
      action(
        icon: Icons.directions_bus,
        label: l10n.track,
        color: const Color(0xFF2376A9),
        onTap: navigate(AppRoutes.adminQuickTrack),
      ),
    ];

    final quickAccessItems = [...quickOptions, ...dailyShortcuts];

    return ColoredBox(
      color: Colors.white,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              key: const ValueKey('admin-dashboard-poster'),
              aspectRatio: 2.05,
              child: ClipRRect(
                child: SafeImageHelper.buildImage(
                  source: bannerSource,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  placeholder: const ColoredBox(color: Color(0xFF303C5C)),
                  fallback: const ColoredBox(
                    color: Color(0xFF303C5C),
                    child: Center(
                      child: Icon(
                        Icons.school_outlined,
                        color: Colors.white,
                        size: 48,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  Text(
                    schoolName,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF222B3C),
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    welcomeText,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF687386),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.zero,
              child: ImportantNewsMarquee(
                items: config.runningItems
                    .map((item) => NewsItem(title: item, description: ''))
                    .toList(),
                height: 36,
                horizontalPadding: 0,
                seamlessLoop: true,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 18),
                  _DashboardSectionTitle(title: l10n.quickAccess),
                  const SizedBox(height: 8),
                  _buildDesktopShortcutGrid(quickAccessItems),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Divider(height: 1, color: Color(0xFFE0E4EB)),
                  ),
                  _DashboardSectionTitle(title: l10n.knowYourSchool),
                  const SizedBox(height: 8),
                  _buildDesktopShortcutGrid(knowYourSchoolItems),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Divider(height: 1, color: Color(0xFFE0E4EB)),
                  ),
                  const _DashboardSectionTitle(title: 'Other Options'),
                  const SizedBox(height: 8),
                  _buildDesktopShortcutGrid(otherMenuItems),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopShortcutGrid(List<Widget> actions) {
    return DashboardIconGrid(
      crossAxisCount: 7,
      maxWebColumns: 7,
      compactWeb: true,
      compactWebItemWidth: 65,
      compactWebChildAspectRatio: 0.68,
      rowSpacing: 4,
      mainAxisExtent: 80,
      children: actions,
    );
  }

  Widget _buildDesktopRightPanel() {
    return Navigator(
      key: _desktopRightNavigatorKey,
      onGenerateRoute: (settings) {
        if (settings.name == Navigator.defaultRouteName) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => _buildDesktopRightDashboard(),
          );
        }
        if (settings.name == AppRoutes.adminQuickDashboardSummary) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => AppRouteAccessGuard(
              allowedRoles: AppRouter.allowedRolesForRoute(settings.name),
              child: _buildDesktopRightSummary(),
            ),
          );
        }
        return AppRouter.onGenerateRoute(settings);
      },
    );
  }

  Widget _buildDesktopRightSummary() {
    return DashboardSummaryView(
      initialRole: 'admin',
      onBack: () => _desktopRightNavigatorKey.currentState?.pop(),
    );
  }

  Widget _buildDesktopRightDashboard() {
    return const MainPageSideSeparators(
      child: DashboardSummaryView(initialRole: 'admin'),
    );
  }
}

class _DashboardFeedCard extends StatefulWidget {
  const _DashboardFeedCard({
    required this.title,
    required this.icon,
    required this.route,
    required this.child,
  });

  final String title;
  final IconData icon;
  final String route;
  final Widget child;

  @override
  State<_DashboardFeedCard> createState() => _DashboardFeedCardState();
}

class _DashboardFeedCardState extends State<_DashboardFeedCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: _hovered ? const Color(0xFFD4DCE8) : const Color(0xFFE1E6ED),
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: const Color(
                0xFF24334F,
              ).withValues(alpha: _hovered ? 0.1 : 0.025),
              blurRadius: _hovered ? 14 : 5,
              offset: Offset(0, _hovered ? 3 : 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
              child: Row(
                children: [
                  Icon(widget.icon, size: 20, color: const Color(0xFF3B4A69)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF303C5C),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        Navigator.of(context).pushNamed(widget.route),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF425779),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(44, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'View all',
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFE8ECF1)),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 280),
              child: Scrollbar(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                  physics: const ClampingScrollPhysics(),
                  child: widget.child,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
    this.desktopCard = false,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;
  final bool desktopCard;

  @override
  Widget build(BuildContext context) {
    if (desktopCard) {
      return _DashboardShortcutTile(
        color: color,
        child: _QuickAction(
          icon: icon,
          label: label,
          color: color,
          onTap: onTap,
        ),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox.expand(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.max,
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
            SizedBox(
              width: 78,
              height: 36,
              child: Align(
                alignment: Alignment.topCenter,
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  softWrap: true,
                  overflow: TextOverflow.visible,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    height: 1.2,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF222222),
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

class _DashboardShortcutTile extends StatefulWidget {
  const _DashboardShortcutTile({required this.child, required this.color});

  final Widget child;
  final Color color;

  @override
  State<_DashboardShortcutTile> createState() => _DashboardShortcutTileState();
}

class _DashboardShortcutTileState extends State<_DashboardShortcutTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: SizedBox.expand(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(child: Center(child: widget.child)),
              AnimatedContainer(
                duration: const Duration(milliseconds: 170),
                curve: Curves.easeOutCubic,
                width: _hovered ? 24 : 0,
                height: 2,
                decoration: BoxDecoration(
                  color: widget.color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardSectionTitle extends StatelessWidget {
  const _DashboardSectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        color: const Color(0xFF303C5C),
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _AdminQuickMenuAction extends StatefulWidget {
  const _AdminQuickMenuAction({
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
  State<_AdminQuickMenuAction> createState() => _AdminQuickMenuActionState();
}

class _AdminQuickMenuActionState extends State<_AdminQuickMenuAction> {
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
                  child: Icon(widget.icon, size: 17, color: Colors.white),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  color: const Color(0xFF687386),
                  fontSize: 9,
                  height: 1.1,
                ),
              ),
            ],
          ),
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
    this.labelFontSize = 10,
    this.maxLabelLines = 3,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final double labelFontSize;
  final int maxLabelLines;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox.expand(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.max,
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
            SizedBox(
              width: 78,
              height: 36,
              child: Align(
                alignment: Alignment.topCenter,
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  softWrap: true,
                  maxLines: maxLabelLines,
                  overflow: TextOverflow.visible,
                  style: GoogleFonts.poppins(
                    fontSize: labelFontSize,
                    height: 1.2,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF222222),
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
