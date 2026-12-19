import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/admin_message.dart';
import '../../models/group_event.dart';
import '../../models/news_item.dart';
import '../../models/school_news.dart';
import '../../models/school_info.dart';
import '../../generated/l10n/app_localizations.dart';
import '../../routes/app_routes.dart';
import '../../services/dummy_data_service.dart';
import '../../services/admin_message_service.dart';
import '../../services/group_event_service.dart';
import '../../services/school_config_service.dart';
import '../../services/school_news_service.dart';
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
import '../../widgets/help_menu_screen.dart';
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
  final _messageService = AdminMessageService();
  final _eventService = GroupEventService();
  final _newsService = SchoolNewsService();
  Future<List<AdminMessage>>? _messagesFuture;
  Future<List<CalendarEvent>>? _eventsFuture;
  Future<List<SchoolNews>>? _newsFuture;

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
      _messagesFuture ??= _messageService.getMessagesForRole('admin');
      _eventsFuture ??= _eventService.getCalendarEvents();
      _newsFuture ??= _newsService.getSchoolNews(onlyPublished: true);
      return _buildDesktopDashboard();
    }
    return PopScope(
      canPop: !context.watch<UserMenuState>().isOpen,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && context.read<UserMenuState>().isOpen) {
          context.read<UserMenuState>().close();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.white,
        appBar: AppBar(
          backgroundColor: desktopWeb
              ? const Color(0xFF303956)
              : AppColors.topBar,
          foregroundColor: desktopWeb ? Colors.white : null,
          toolbarHeight: desktopWeb ? 50 : null,
          centerTitle: !desktopWeb,
          titleSpacing: desktopWeb ? 16 : null,
          title: desktopWeb
              ? Row(
                  children: [
                    const Icon(Icons.school_outlined, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        context.watch<SchoolConfigService>().schoolName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      'ADMIN DASHBOARD',
                      style: GoogleFonts.poppins(
                        color: Colors.white.withValues(alpha: 0.82),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                )
              : Text(
                  context.watch<SchoolConfigService>().schoolName,
                  style: AppTextStyles.appTitle,
                ),
          automaticallyImplyLeading: false,
        ),
        body: LayoutBuilder(
          builder: (context, _) {
            final dashboardContent = Stack(
              children: [
                // Main body content
                _selectedBottomIndex == 2
                    ? const HelpMenuScreen()
                    : _selectedBottomIndex == 3
                    ? const SupportScreen()
                    : FutureBuilder<SchoolInfo>(
                        future: DummyDataService.getSchoolInfo(),
                        builder: (context, snapshot) {
                          final config = context.watch<SchoolConfigService>();
                          final schoolName = config.schoolName.isNotEmpty
                              ? config.schoolName
                              : snapshot.data?.name ?? 'MMHS';
                          final welcomeText = config.welcome.isNotEmpty
                              ? config.welcome
                              : 'Welcome ${context.watch<AppState>().currentUserId ?? 'Admin'}';

                          final schoolContent = SingleChildScrollView(
                            padding: EdgeInsets.fromLTRB(
                              webLayout ? 24 : 0,
                              desktopWeb
                                  ? 18
                                  : webLayout
                                  ? 12
                                  : 0,
                              webLayout ? 24 : 0,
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
                                      borderRadius: BorderRadius.circular(
                                        webLayout ? 12 : 0,
                                      ),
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
                                              AppRoutes.adminQuickWriteMessage,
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
                                        label: l10n.announcement,
                                        color: Color(0xFF43A047),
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
                                    children: [
                                      _QuickAction(
                                        icon: webLayout
                                            ? Icons.grid_view_outlined
                                            : Icons.menu,
                                        label: l10n.otherMenu,
                                        color: Color(0xFFB91C1C),
                                        onTap: () {
                                          Navigator.of(context).pushNamed(
                                            AppRoutes.adminOtherOptions,
                                          );
                                        },
                                      ),
                                      _QuickAction(
                                        icon: webLayout
                                            ? Icons.group_outlined
                                            : Icons.group,
                                        label: l10n.listStudents,
                                        color: Color(0xFFF59E0B),
                                        onTap: () {
                                          Navigator.of(context).pushNamed(
                                            AppRoutes.adminListStudents,
                                          );
                                        },
                                      ),
                                      _QuickAction(
                                        icon: webLayout
                                            ? Icons.person_outline
                                            : Icons.person,
                                        label: l10n.listTeachers,
                                        color: Color(0xFFF43F5E),
                                        onTap: () {
                                          Navigator.of(context).pushNamed(
                                            AppRoutes.adminListTeachers,
                                          );
                                        },
                                      ),
                                      _QuickAction(
                                        icon: webLayout
                                            ? Icons.class_outlined
                                            : Icons.class_,
                                        label: l10n.listClasses,
                                        color: Color(0xFF16A34A),
                                        onTap: () {
                                          Navigator.of(context).pushNamed(
                                            AppRoutes.adminListClasses,
                                          );
                                        },
                                      ),
                                      _QuickAction(
                                        icon: webLayout
                                            ? Icons.group_work_outlined
                                            : Icons.group_work,
                                        label: l10n.listOtherGroups,
                                        color: Color(0xFF7C3AED),
                                        onTap: () {
                                          Navigator.of(context).pushNamed(
                                            AppRoutes.adminOtherGroups,
                                          );
                                        },
                                      ),
                                      _QuickAction(
                                        icon: webLayout
                                            ? Icons.edit_note_outlined
                                            : Icons.edit,
                                        label: l10n.write,
                                        color: Color(0xFFF97316),
                                        onTap: () {
                                          Navigator.of(
                                            context,
                                          ).pushNamed(AppRoutes.adminWrite);
                                        },
                                      ),
                                      _QuickAction(
                                        icon: webLayout
                                            ? Icons.newspaper_outlined
                                            : Icons.newspaper,
                                        label: l10n.schoolNews,
                                        color: Color(0xFF3B82F6),
                                        onTap: () {
                                          Navigator.of(context).pushNamed(
                                            AppRoutes.adminSchoolNews,
                                          );
                                        },
                                      ),
                                      _QuickAction(
                                        icon: webLayout
                                            ? Icons.medical_services_outlined
                                            : Icons.medical_services,
                                        label: l10n.medicalEventList,
                                        color: Color(0xFF92400E),
                                        onTap: () {
                                          Navigator.of(context).pushNamed(
                                            AppRoutes.adminMedicalEventList,
                                          );
                                        },
                                      ),
                                      _QuickAction(
                                        icon: webLayout
                                            ? Icons.location_on_outlined
                                            : Icons.location_on,
                                        label: l10n.trackBusGps,
                                        color: Color(0xFF0EA5E9),
                                        onTap: () {
                                          Navigator.of(context).pushNamed(
                                            AppRoutes.adminTrackBusGps,
                                          );
                                        },
                                      ),
                                      _QuickAction(
                                        icon: webLayout
                                            ? Icons.badge_outlined
                                            : Icons.badge,
                                        label: l10n.employeeAttendance,
                                        color: Color(0xFF2563EB),
                                        onTap: () {
                                          Navigator.of(context).pushNamed(
                                            AppRoutes.adminEmployeeAttendance,
                                          );
                                        },
                                      ),
                                      _QuickAction(
                                        icon: webLayout
                                            ? Icons.event_available_outlined
                                            : Icons.approval,
                                        label: l10n.employeeLeaveApproval,
                                        color: Color(0xFF16A34A),
                                        onTap: () {
                                          Navigator.of(context).pushNamed(
                                            AppRoutes.adminEmpLeaveApproval,
                                          );
                                        },
                                      ),
                                      _QuickAction(
                                        icon: webLayout
                                            ? Icons.people_alt_outlined
                                            : Icons.people_alt,
                                        label: l10n.oneOnOne,
                                        color: Color(0xFF4F46E5),
                                        onTap: () {
                                          Navigator.of(
                                            context,
                                          ).pushNamed(AppRoutes.adminOneOnOne);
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
          currentIndex: _selectedBottomIndex,
          onItemSelected: (index) async {
            switch (index) {
              case 0:
                Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.adminDashboard,
                  (route) => false,
                );
                break;
              case 2:
                setState(() => _selectedBottomIndex = 2);
                break;
              case 3:
                setState(() => _selectedBottomIndex = 3);
                break;
            }
          },
        ),
      ),
    );
  }

  Widget _buildDesktopDashboard() {
    return ColoredBox(
      color: const Color(0xFFF4F6F9),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _DashboardFeedCard(
                      title: 'New Messages',
                      icon: Icons.mark_email_unread_outlined,
                      route: AppRoutes.adminQuickMessages,
                      child: FutureBuilder<List<AdminMessage>>(
                        future: _messagesFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const _DashboardLoadingState();
                          }
                          if (snapshot.hasError) {
                            return _DashboardErrorState(
                              message: 'Unable to load messages.',
                              onRetry: () => setState(
                                () => _messagesFuture = _messageService
                                    .getMessagesForRole('admin'),
                              ),
                            );
                          }
                          final messages = [...?snapshot.data]
                            ..sort((a, b) {
                              final aDate =
                                  a.createdAt ??
                                  DateTime.fromMillisecondsSinceEpoch(0);
                              final bDate =
                                  b.createdAt ??
                                  DateTime.fromMillisecondsSinceEpoch(0);
                              return bDate.compareTo(aDate);
                            });
                          if (messages.isEmpty) {
                            return const _DashboardEmptyState(
                              message: 'No messages available.',
                            );
                          }
                          return Column(
                            children: [
                              for (final message in messages)
                                _DashboardListRow(
                                  icon: message.read
                                      ? Icons.mark_email_read_outlined
                                      : Icons.mark_email_unread_outlined,
                                  color: message.read
                                      ? const Color(0xFF8490A3)
                                      : const Color(0xFF3D74C5),
                                  title: message.subject,
                                  subtitle: message.senderName,
                                  trailing: message.createdAt == null
                                      ? ''
                                      : DateFormat(
                                          'd MMM',
                                        ).format(message.createdAt!),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DashboardFeedCard(
                      title: 'News',
                      icon: Icons.newspaper_outlined,
                      route: AppRoutes.adminSchoolNews,
                      child: FutureBuilder<List<SchoolNews>>(
                        future: _newsFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const _DashboardLoadingState();
                          }
                          if (snapshot.hasError) {
                            return _DashboardErrorState(
                              message: 'Unable to load school news.',
                              onRetry: () => setState(
                                () => _newsFuture = _newsService.getSchoolNews(
                                  onlyPublished: true,
                                ),
                              ),
                            );
                          }
                          final news = [...?snapshot.data]
                            ..sort((a, b) {
                              final aDate =
                                  a.date ??
                                  DateTime.fromMillisecondsSinceEpoch(0);
                              final bDate =
                                  b.date ??
                                  DateTime.fromMillisecondsSinceEpoch(0);
                              return bDate.compareTo(aDate);
                            });
                          if (news.isEmpty) {
                            return const _DashboardEmptyState(
                              message: 'No published news.',
                            );
                          }
                          return Column(
                            children: [
                              for (final item in news)
                                _DashboardListRow(
                                  icon: Icons.article_outlined,
                                  color: const Color(0xFFB36B2E),
                                  title: item.title,
                                  subtitle: item.news,
                                  trailing: item.date == null
                                      ? ''
                                      : DateFormat('d MMM').format(item.date!),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _DashboardFeedCard(
                      title: 'Upcoming Events',
                      icon: Icons.event_note_outlined,
                      route: AppRoutes.adminQuickCalendar,
                      child: FutureBuilder<List<CalendarEvent>>(
                        future: _eventsFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const _DashboardLoadingState();
                          }
                          if (snapshot.hasError) {
                            return _DashboardErrorState(
                              message: 'Unable to load events.',
                              onRetry: () => setState(
                                () => _eventsFuture = _eventService
                                    .getCalendarEvents(),
                              ),
                            );
                          }
                          final today = DateTime.now();
                          final events = [
                            ...?snapshot.data,
                          ]..sort((a, b) => a.startDate.compareTo(b.startDate));
                          final upcoming = events
                              .where(
                                (event) => !DateUtils.dateOnly(
                                  event.startDate,
                                ).isBefore(DateUtils.dateOnly(today)),
                              )
                              .take(4)
                              .toList();
                          if (upcoming.isEmpty) {
                            return const _DashboardEmptyState(
                              message: 'No upcoming events.',
                            );
                          }
                          return Column(
                            children: [
                              for (final event in upcoming)
                                _DashboardListRow(
                                  icon: Icons.event_available_outlined,
                                  color: const Color(0xFF269B79),
                                  title: event.title,
                                  subtitle: event.category ?? event.description,
                                  trailing: DateFormat(
                                    'd MMM',
                                  ).format(event.startDate),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DashboardFeedCard(
                      title: 'Calendar',
                      icon: Icons.calendar_month_outlined,
                      route: AppRoutes.adminQuickCalendar,
                      child: FutureBuilder<List<CalendarEvent>>(
                        future: _eventsFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const _DashboardLoadingState();
                          }
                          if (snapshot.hasError) {
                            return _DashboardErrorState(
                              message: 'Calendar events are unavailable.',
                              onRetry: () => setState(
                                () => _eventsFuture = _eventService
                                    .getCalendarEvents(),
                              ),
                            );
                          }
                          return _DashboardMonthCalendar(
                            events: snapshot.data ?? const [],
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardFeedCard extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE1E6ED)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
            child: Row(
              children: [
                Icon(icon, size: 19, color: const Color(0xFF3B4A69)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF303956),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pushNamed(route),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF425779),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size(44, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('View all', style: TextStyle(fontSize: 11)),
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
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardListRow extends StatelessWidget {
  const _DashboardListRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 58),
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF0F2F5))),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.isEmpty ? 'Untitled' : title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF303847),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle.trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF747E8E),
                        fontSize: 10,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (trailing.isNotEmpty) ...[
            const SizedBox(width: 8),
            Text(
              trailing,
              style: const TextStyle(color: Color(0xFF7C8798), fontSize: 10),
            ),
          ],
        ],
      ),
    );
  }
}

class _DashboardLoadingState extends StatelessWidget {
  const _DashboardLoadingState();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 84,
      child: Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
}

class _DashboardEmptyState extends StatelessWidget {
  const _DashboardEmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      child: Text(
        message,
        style: const TextStyle(color: Color(0xFF778294), fontSize: 12),
      ),
    );
  }
}

class _DashboardErrorState extends StatelessWidget {
  const _DashboardErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 84,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              style: const TextStyle(color: Color(0xFF9A5151), fontSize: 12),
            ),
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(
                minimumSize: const Size(60, 30),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Retry', style: TextStyle(fontSize: 11)),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardMonthCalendar extends StatelessWidget {
  const _DashboardMonthCalendar({required this.events});

  final List<CalendarEvent> events;

  @override
  Widget build(BuildContext context) {
    final month = DateTime.now();
    final firstOfMonth = DateTime(month.year, month.month);
    final leadingDays = firstOfMonth.weekday % 7;
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final cellCount = ((leadingDays + daysInMonth + 6) ~/ 7) * 7;
    final eventDates = events
        .map((event) => DateUtils.dateOnly(event.startDate))
        .toSet();
    const weekdays = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  DateFormat.yMMMM().format(month),
                  style: const TextStyle(
                    color: Color(0xFF35425B),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(
                  context,
                ).pushNamed(AppRoutes.adminQuickCalendar),
                style: TextButton.styleFrom(
                  minimumSize: const Size(55, 28),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Open', style: TextStyle(fontSize: 10)),
              ),
            ],
          ),
          Row(
            children: [
              for (final weekday in weekdays)
                Expanded(
                  child: Center(
                    child: Text(
                      weekday,
                      style: const TextStyle(
                        color: Color(0xFF8993A2),
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 5),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: cellCount,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisExtent: 30,
            ),
            itemBuilder: (context, index) {
              final day = index - leadingDays + 1;
              if (day < 1 || day > daysInMonth) return const SizedBox.shrink();
              final date = DateTime(month.year, month.month, day);
              final hasEvent = eventDates.contains(date);
              final today = DateUtils.isSameDay(date, DateTime.now());
              return Center(
                child: Container(
                  width: 25,
                  height: 25,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: hasEvent
                        ? const Color(0xFF4F83CC)
                        : Colors.transparent,
                    shape: BoxShape.circle,
                    border: today && !hasEvent
                        ? Border.all(color: const Color(0xFF4F83CC))
                        : null,
                  ),
                  child: Text(
                    '$day',
                    style: TextStyle(
                      color: hasEvent ? Colors.white : const Color(0xFF3F4857),
                      fontSize: 10,
                      fontWeight: today || hasEvent
                          ? FontWeight.w700
                          : FontWeight.w400,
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
    final webLayout = kIsWeb;
    return GestureDetector(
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
          if (webLayout)
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 3,
              softWrap: true,
              overflow: TextOverflow.visible,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF222222),
              ),
            )
          else
            Expanded(
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 3,
                softWrap: true,
                overflow: TextOverflow.visible,
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF222222),
                ),
              ),
            ),
        ],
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
    final webLayout = kIsWeb;
    return GestureDetector(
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
          if (webLayout)
            Text(
              label,
              textAlign: TextAlign.center,
              softWrap: true,
              maxLines: 3,
              overflow: TextOverflow.visible,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF222222),
              ),
            )
          else
            SizedBox(
              height: 45,
              child: Text(
                label,
                textAlign: TextAlign.center,
                softWrap: true,
                maxLines: 3,
                overflow: TextOverflow.visible,
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  height: 1.2,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF222222),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
