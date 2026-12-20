import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../generated/l10n/app_localizations.dart';
import '../../models/group.dart';
import '../../routes/app_routes.dart';
import '../../services/app_state.dart';
import '../../services/group_service.dart';
import '../../services/student_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/navigation/app_bottom_navigation.dart';

const _moreOptions = <_MoreOption>[
  _MoreOption(
    icon: Icons.info,
    label: 'Group Info',
    color: Color(0xFF2563EB),
    route: AppRoutes.studentMoreOptionsGroupInfo,
    requiresGroup: true,
  ),
  _MoreOption(
    icon: Icons.calendar_month,
    label: 'Future Event Calendar',
    color: Color(0xFFF59E0B),
    route: AppRoutes.studentMoreOptionsFutureEvents,
    requiresGroup: true,
  ),
  _MoreOption(
    icon: Icons.book,
    label: 'HW Today in class',
    color: Color(0xFFEF4444),
    route: AppRoutes.studentMoreOptionsHomework,
    requiresGroup: true,
  ),
  _MoreOption(
    icon: Icons.mail,
    label: 'Group Messages',
    color: Color(0xFF16A34A),
    route: AppRoutes.studentMoreOptionsGroupMessages,
    requiresGroup: true,
  ),
  _MoreOption(
    icon: Icons.edit,
    label: 'Write Message',
    color: Color(0xFF9333EA),
    route: AppRoutes.studentDashboardWriteMessage,
  ),
  _MoreOption(
    icon: Icons.people,
    label: 'Class Demography',
    color: Color(0xFF06B6D4),
  ),
  _MoreOption(
    icon: Icons.library_books,
    label: 'Class Resources',
    color: Color(0xFF8B5CF6),
    route: AppRoutes.studentMoreOptionsClassResources,
    requiresGroup: true,
  ),
  _MoreOption(
    icon: Icons.photo_camera,
    label: 'Photos News',
    color: Color(0xFFEC4899),
    route: AppRoutes.studentMoreOptionsPhotosNews,
    requiresGroup: true,
  ),
  _MoreOption(
    icon: Icons.schedule,
    label: 'Class TimeTable',
    color: Color(0xFF3B82F6),
    route: AppRoutes.studentMoreOptionsClassTimetable,
    requiresGroup: true,
  ),
  _MoreOption(
    icon: Icons.today,
    label: 'Class Planner',
    color: Color(0xFF10B981),
    route: AppRoutes.studentMoreOptionsClassPlanner,
    requiresGroup: true,
  ),
  _MoreOption(
    icon: Icons.videocam,
    label: 'Video Conf',
    color: Color(0xFFDC2626),
  ),
  _MoreOption(
    icon: Icons.description,
    label: 'Class FilePlan',
    color: Color(0xFF64748B),
    route: AppRoutes.studentMoreOptionsClassFilePlan,
    requiresGroup: true,
  ),
  _MoreOption(
    icon: Icons.assignment,
    label: 'Online Assignment',
    color: Color(0xFFF97316),
    route: AppRoutes.studentMoreOptionsOnlineAssignment,
    requiresGroup: true,
  ),
  _MoreOption(
    icon: Icons.assessment,
    label: 'Online Assessment',
    color: Color(0xFF6366F1),
  ),
];

class _MoreOption {
  const _MoreOption({
    required this.icon,
    required this.label,
    required this.color,
    this.route,
    this.requiresGroup = false,
  });

  final IconData icon;
  final String label;
  final Color color;
  final String? route;
  final bool requiresGroup;
}

/// More options screen for the student's assigned class/group.
class StudentMoreOptionsScreen extends StatefulWidget {
  const StudentMoreOptionsScreen({
    super.key,
    this.profileService,
    this.groupService,
    this.embedded = false,
    this.onPanelBack,
    this.onOpenDestination,
  });

  final StudentService? profileService;
  final GroupService? groupService;
  final bool embedded;
  final VoidCallback? onPanelBack;
  final void Function(String route, Object? arguments)? onOpenDestination;

  @override
  State<StudentMoreOptionsScreen> createState() =>
      _StudentMoreOptionsScreenState();
}

class _StudentMoreOptionsScreenState extends State<StudentMoreOptionsScreen> {
  late Future<Group?> _groupFuture;

  @override
  void initState() {
    super.initState();
    _groupFuture = _loadStudentGroup();
  }

  Future<Group?> _loadStudentGroup() async {
    final appState = context.read<AppState>();
    await appState.initialization;
    final token = appState.currentAuthToken?.trim() ?? '';
    if (!appState.isInitialized ||
        !appState.isLoggedIn ||
        AppState.normalizeSupportedRole(appState.currentUserRole) !=
            'student' ||
        token.isEmpty) {
      throw StateError('Sign in with a student account to load your class.');
    }

    final profile = await (widget.profileService ?? StudentService())
        .getCurrentProfile(token: token);
    final groups = await (widget.groupService ?? GroupService()).getGroups(
      refresh: true,
    );
    return _resolveStudentGroup(profile, groups);
  }

  Group? _resolveStudentGroup(StudentRecord profile, List<Group> groups) {
    String normalize(String value) =>
        value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

    final className = normalize(profile.className);
    final section = normalize(profile.section);
    final signatures = <String>{};
    if (className.isNotEmpty && section.isNotEmpty) {
      signatures.add('$className$section');
      final classNumber = RegExp(
        r'\d+',
      ).allMatches(profile.className).map((match) => match.group(0)!).join();
      if (classNumber.isNotEmpty) signatures.add('$classNumber$section');
    }

    final matches = groups.where((group) {
      final candidates = [
        group.name,
        group.code,
        group.description,
        group.id,
      ].map(normalize);
      return candidates.any(
        (candidate) =>
            signatures.any((signature) => candidate.contains(signature)),
      );
    }).toList();
    if (matches.length == 1) return matches.single;

    final classGroups = groups
        .where(
          (group) =>
              const {'main', 'class'}.contains(group.type.trim().toLowerCase()),
        )
        .toList();
    return classGroups.length == 1 ? classGroups.single : null;
  }

  void _openOption(_MoreOption option, Group? group) {
    final localizations = AppLocalizations.of(context);
    final route = option.route;
    if (route == null) {
      _showUnavailable(
        context,
        option.label,
        localizations.studentMoreOptionUnavailable,
      );
      return;
    }
    if (option.requiresGroup && group == null) {
      _showUnavailable(
        context,
        option.label,
        localizations.studentGroupContextUnavailable,
      );
      return;
    }
    final arguments = option.requiresGroup ? group : null;
    final onOpenDestination = widget.onOpenDestination;
    if (onOpenDestination != null) {
      onOpenDestination(route, arguments);
      return;
    }
    Navigator.of(context).pushNamed(route, arguments: arguments);
  }

  @override
  Widget build(BuildContext context) {
    final optionsBody = FutureBuilder<Group?>(
      future: _groupFuture,
      builder: (context, snapshot) {
        final group = snapshot.data;
        final localizations = AppLocalizations.of(context);
        final menuContent = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Menu',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF222222),
              ),
            ),
            const SizedBox(height: 10),
            if (group != null) ...[
              Text(
                group.name,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF222222),
                ),
              ),
              if (group.type.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                _groupDetail('Type', group.type),
              ],
              if (group.description.trim().isNotEmpty)
                _groupDetail('Description', group.description),
              if (group.status.trim().isNotEmpty)
                _groupDetail('Status', group.status),
              if (group.year.trim().isNotEmpty)
                _groupDetail('Year', group.year),
              const SizedBox(height: 14),
            ] else if (snapshot.connectionState == ConnectionState.waiting) ...[
              const SizedBox(height: 10),
              const Center(child: CircularProgressIndicator()),
              const SizedBox(height: 14),
            ] else ...[
              Text(
                snapshot.hasError
                    ? '${localizations.studentGroupContextUnavailable}\n${snapshot.error}'
                    : localizations.studentGroupContextUnavailable,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.secondaryText,
                ),
              ),
              if (snapshot.hasError)
                TextButton.icon(
                  onPressed: () =>
                      setState(() => _groupFuture = _loadStudentGroup()),
                  icon: const Icon(Icons.refresh),
                  label: Text(localizations.retry),
                ),
              const SizedBox(height: 14),
            ],
            LayoutBuilder(
              builder: (context, constraints) {
                final screenWidth = MediaQuery.sizeOf(context).width;
                final webDesktop = kIsWeb && screenWidth >= 1100;
                final crossAxisCount = kIsWeb
                    ? screenWidth >= 1100
                          ? 7
                          : screenWidth >= 900
                          ? 6
                          : screenWidth >= 700
                          ? 5
                          : screenWidth >= 360
                          ? 6
                          : 4
                    : constraints.maxWidth >= 600
                    ? 5
                    : constraints.maxWidth >= 360
                    ? 4
                    : 3;

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: kIsWeb ? 6 : 10,
                    mainAxisSpacing: kIsWeb ? 8 : 10,
                    childAspectRatio: kIsWeb
                        ? webDesktop
                              ? 0.82
                              : 0.92
                        : 0.86,
                  ),
                  itemCount: _moreOptions.length,
                  itemBuilder: (context, index) {
                    final option = _moreOptions[index];
                    return _MoreOptionTile(
                      icon: option.icon,
                      label: option.label,
                      color: option.color,
                      onTap: () => _openOption(option, group),
                    );
                  },
                );
              },
            ),
          ],
        );
        if (widget.embedded) return menuContent;
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            child: menuContent,
          ),
        );
      },
    );
    if (widget.embedded) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Back to shortcuts',
                onPressed: widget.onPanelBack,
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
          optionsBody,
        ],
      );
    }
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.topBar,
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () => navigateBack(context),
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.white),
        ),
        title: Text(
          'More Options',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: optionsBody,
      bottomNavigationBar: const AppBottomNavigation(),
    );
  }

  Widget _groupDetail(String label, String value) => Padding(
    padding: const EdgeInsets.only(top: 2),
    child: Text(
      '$label: $value',
      style: GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: const Color(0xFF222222),
      ),
    ),
  );
}

void _showUnavailable(BuildContext context, String label, String message) {
  final localizations = AppLocalizations.of(context);
  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(label),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(localizations.ok),
        ),
      ],
    ),
  );
}

class _MoreOptionTile extends StatelessWidget {
  const _MoreOptionTile({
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
  Widget build(BuildContext context) {
    final webTile = kIsWeb;
    return Semantics(
      label: label,
      button: true,
      onTap: onTap,
      child: ExcludeSemantics(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: webTile ? 32 : 28,
                  height: webTile ? 32 : 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(webTile ? 8 : 3),
                  ),
                  child: Icon(icon, size: 16, color: AppColors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.visible,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: webTile ? FontWeight.w400 : FontWeight.w500,
                    color: const Color(0xFF222222),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
