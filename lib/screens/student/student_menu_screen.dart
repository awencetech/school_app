import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../generated/l10n/app_localizations.dart';
import '../../routes/app_routes.dart';
import '../../services/app_state.dart';
import '../../services/student_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/dashboard_bottom_nav.dart';
import '../../widgets/help_menu_screen.dart';
import '../../widgets/navigation/app_bottom_navigation.dart';
import '../support/support_screen.dart';
import 'student_achievements_awards_page.dart';
import 'student_attendance_page.dart';
import 'student_diary_page.dart';
import 'student_exam_results_page.dart';
import 'student_fee_information_page.dart';
import 'student_info_screen.dart';
import 'student_medical_page.dart';
import 'student_ptm_page.dart';
import 'student_resources_page.dart';
import 'student_uniform_request_page.dart';

class StudentMenuScreen extends StatefulWidget {
  const StudentMenuScreen({
    super.key,
    this.name,
    this.studentId,
    this.admissionNo,
    this.grade,
    this.year,
    this.status,
    this.imageUrl,
    this.profileService,
  });

  final String? name;
  final String? studentId;
  final String? admissionNo;
  final String? grade;
  final String? year;
  final String? status;
  final String? imageUrl;
  final StudentService? profileService;

  @override
  State<StudentMenuScreen> createState() => _StudentMenuScreenState();
}

class _StudentMenuScreenState extends State<StudentMenuScreen> {
  late Future<StudentRecord?> _profileFuture;
  int _selectedBottomIndex = 0;

  bool get _isEmbeddedProfileView =>
      widget.name != null ||
      widget.studentId != null ||
      widget.admissionNo != null ||
      widget.grade != null ||
      widget.year != null ||
      widget.status != null ||
      widget.imageUrl != null;

  @override
  void initState() {
    super.initState();
    if (!_isEmbeddedProfileView) _profileFuture = _loadProfile();
  }

  Future<StudentRecord?> _loadProfile() async {
    final appState = context.read<AppState>();
    await appState.initialization;
    final token = appState.currentAuthToken?.trim() ?? '';
    if (!appState.isInitialized ||
        !appState.isLoggedIn ||
        AppState.normalizeSupportedRole(appState.currentUserRole) !=
            'student' ||
        token.isEmpty) {
      throw StateError('Sign in with a student account to load your profile.');
    }
    return (widget.profileService ?? StudentService()).getCurrentProfile(
      token: token,
    );
  }

  Future<void> _selectBottomItem(int index) async {
    switch (index) {
      case 0:
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil(AppRoutes.studentDashboard, (route) => false);
        return;
      case 1:
        setState(() => _selectedBottomIndex = index);
        await Navigator.of(context).pushNamed(AppRoutes.studentDashboardInfo);
        if (mounted) setState(() => _selectedBottomIndex = 0);
        return;
      case 2:
      case 3:
        setState(() => _selectedBottomIndex = index);
        return;
    }
  }

  Widget _previewImageWidget(
    String src, {
    BoxFit fit = BoxFit.cover,
    double? width,
    double? height,
  }) {
    if (src.startsWith('data:')) {
      try {
        final comma = src.indexOf(',');
        if (comma < 0) return const Icon(Icons.broken_image);
        return Image.memory(
          base64Decode(src.substring(comma + 1)),
          fit: fit,
          width: width,
          height: height,
          errorBuilder: (_, _, _) => const Icon(Icons.broken_image),
        );
      } catch (_) {
        return const Icon(Icons.broken_image);
      }
    }

    if (src.startsWith('http://') || src.startsWith('https://') || kIsWeb) {
      return Image.network(
        src,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (_, _, _) => const Icon(Icons.image_not_supported),
      );
    }

    try {
      return Image.file(
        File(src),
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (_, _, _) => const Icon(Icons.broken_image),
      );
    } catch (_) {
      return const Icon(Icons.broken_image);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isEmbeddedProfileView) return _buildEmbeddedProfileView(context);

    AppLocalizations? localizations;
    try {
      localizations = AppLocalizations.of(context);
    } catch (_) {
      localizations = null;
    }
    final navItems = [
      BottomNavigationBarItem(
        icon: const Icon(Icons.home),
        label: localizations?.home ?? 'Home',
      ),
      BottomNavigationBarItem(
        icon: const Icon(Icons.person),
        label: localizations?.user ?? 'User',
      ),
      BottomNavigationBarItem(
        icon: const Icon(Icons.info),
        label: localizations?.help ?? 'Help',
      ),
      BottomNavigationBarItem(
        icon: const Icon(Icons.help),
        label: localizations?.support ?? 'Support',
      ),
      BottomNavigationBarItem(
        icon: const Icon(Icons.logout),
        label: localizations?.logout ?? 'Logout',
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.topBar,
        foregroundColor: AppColors.white,
        leading: Semantics(
          label: 'Back',
          button: true,
          onTap: () =>
              navigateBack(context, fallbackRoute: AppRoutes.studentDashboard),
          child: ExcludeSemantics(
            child: IconButton(
              tooltip: 'Back',
              onPressed: () => navigateBack(
                context,
                fallbackRoute: AppRoutes.studentDashboard,
              ),
              icon: const Icon(Icons.arrow_back_ios_new),
            ),
          ),
        ),
        title: Text(
          'Student Menu',
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: _selectedBottomIndex == 2
            ? const HelpMenuScreen()
            : _selectedBottomIndex == 3
            ? const SupportScreen()
            : _buildMenuBody(context, localizations),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: ReusableBottomNavigationBar(
          currentIndex: _selectedBottomIndex,
          onItemSelected: _selectBottomItem,
          logoutCancelLabel: localizations?.staySignedIn ?? 'Stay signed in',
          items: navItems,
        ),
      ),
    );
  }

  Widget _buildMenuBody(BuildContext context, AppLocalizations? localizations) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scaledFontSize = MediaQuery.textScalerOf(context).scale(12);
        final isLargeText = scaledFontSize >= 18;
        final columns = isLargeText
            ? constraints.maxWidth < 520
                  ? 2
                  : constraints.maxWidth < 900
                  ? 3
                  : 4
            : constraints.maxWidth < 520
            ? 3
            : constraints.maxWidth < 900
            ? 4
            : 5;
        final cardExtent = 90 + 3 * 1.15 * scaledFontSize;
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildProfileCard(localizations),
                  const SizedBox(height: 22),
                  Text(
                    'Student Services',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _studentMenuItems.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      mainAxisExtent: cardExtent < 132 ? 132 : cardExtent,
                    ),
                    itemBuilder: (context, index) {
                      final item = _studentMenuItems[index];
                      return _StudentServiceCard(
                        entry: item,
                        onTap: () =>
                            Navigator.of(context).pushNamed(item.route),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileCard(AppLocalizations? localizations) {
    return FutureBuilder<StudentRecord?>(
      future: _profileFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _ProfileCardLoading();
        }
        if (snapshot.hasError) {
          return _ProfileCardMessage(
            message: snapshot.error.toString().replaceFirst('Bad state: ', ''),
            retryLabel:
                localizations?.retryStudentProfile ?? 'Retry student profile',
            onRetry: () {
              setState(() {
                _profileFuture = _loadProfile();
              });
            },
          );
        }
        final student = snapshot.data;
        if (student == null) {
          return _ProfileCardMessage(
            message:
                localizations?.studentProfileUnavailable ??
                'Student information is currently unavailable.',
          );
        }

        final group = [
          student.className,
          student.section,
        ].where((value) => value.trim().isNotEmpty).join(' - ');
        return _ProfileCard(
          name: student.name,
          studentId: student.studentId,
          admissionNumber: student.admissionNumber,
          group: group,
          imageUrl: student.imageUrl,
          imageBuilder: _previewImageWidget,
        );
      },
    );
  }

  Widget _buildEmbeddedProfileView(BuildContext context) {
    final items = <_LegacyMenuItem>[
      _LegacyMenuItem(
        Icons.info,
        'Student Info',
        const Color(0xFF26C6DA),
        () => _pushLegacy(context, const StudentInfoScreen()),
      ),
      _LegacyMenuItem(
        Icons.calendar_today,
        'Attendance / Apply Leave',
        const Color(0xFFF57C00),
        () => _pushLegacy(context, const StudentAttendancePage()),
      ),
      _LegacyMenuItem(
        Icons.bar_chart,
        'Exam Score',
        const Color(0xFF2E7D32),
        () => _pushLegacy(context, const StudentExamResultsPage()),
      ),
      _LegacyMenuItem(
        Icons.menu_book,
        'Student Diary',
        const Color(0xFF26C6DA),
        () => _pushLegacy(context, const StudentDiaryPage()),
      ),
      _LegacyMenuItem(
        Icons.emoji_events,
        'Achievements\nAwards',
        const Color(0xFF8E24AA),
        () => _pushLegacy(context, const StudentAchievementsAwardsPage()),
      ),
      _LegacyMenuItem(
        Icons.payments,
        'Fee Information',
        const Color(0xFFB0C400),
        () => _pushLegacy(context, const StudentFeeInformationPage()),
      ),
      _LegacyMenuItem(
        Icons.checkroom,
        'Size & Uniform\nOrdering',
        const Color(0xFF2196F3),
        () => _pushLegacy(context, const StudentUniformRequestPage()),
      ),
      _LegacyMenuItem(
        Icons.medical_services,
        'Medical',
        const Color(0xFF90A4AE),
        () => _pushLegacy(context, const StudentMedicalPage()),
      ),
      _LegacyMenuItem(
        Icons.folder,
        'Student Resources',
        const Color(0xFFD84315),
        () => _pushLegacy(context, const StudentResourcesPage()),
      ),
      _LegacyMenuItem(
        Icons.assignment_turned_in,
        'PTM Status',
        const Color(0xFF0D47A1),
        () => _pushLegacy(context, const StudentPtmPage()),
      ),
    ];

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
          'MMHS',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Student Menu',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF222222),
                ),
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, thickness: 1, color: Color(0xFFE5E7EB)),
              const SizedBox(height: 16),
              if (widget.name?.trim().isNotEmpty == true)
                Text(
                  widget.name!,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF222222),
                  ),
                ),
              const SizedBox(height: 12),
              SizedBox(
                width: 72,
                height: 72,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: widget.imageUrl?.isNotEmpty == true
                      ? _previewImageWidget(widget.imageUrl!)
                      : Container(color: Colors.black),
                ),
              ),
              const SizedBox(height: 12),
              _legacyProfileLine('Student ID', widget.studentId),
              _legacyProfileLine('Admission No', widget.admissionNo),
              _legacyProfileLine('Grade', widget.grade),
              _legacyProfileLine('Year', widget.year),
              _legacyProfileLine('Status', widget.status),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.68,
                ),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return _StudentMenuTile(
                    icon: item.icon,
                    label: item.label,
                    color: item.color,
                    onTap: item.onTap,
                  );
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(),
    );
  }

  Widget _legacyProfileLine(String label, String? value) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(
      '$label : ${value ?? ''}',
      style: GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: const Color(0xFF222222),
      ),
    ),
  );

  void _pushLegacy(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }
}

const _studentMenuItems = <_StudentMenuEntry>[
  _StudentMenuEntry(
    icon: Icons.info_outline,
    label: 'Student Info',
    color: Color(0xFF26AFC0),
    route: AppRoutes.studentMenuStudentInfo,
  ),
  _StudentMenuEntry(
    icon: Icons.calendar_today,
    label: 'Attendance / Apply Leave',
    color: Color(0xFFF57C00),
    route: AppRoutes.studentMenuApplyLeave,
  ),
  _StudentMenuEntry(
    icon: Icons.bar_chart,
    label: 'Exam Score',
    color: Color(0xFF2E7D32),
    route: AppRoutes.studentMenuExamScore,
  ),
  _StudentMenuEntry(
    icon: Icons.menu_book,
    label: 'Student Diary',
    color: Color(0xFF26AFC0),
    route: AppRoutes.studentMenuStudentDiary,
  ),
  _StudentMenuEntry(
    icon: Icons.emoji_events,
    label: 'Achievements',
    color: Color(0xFF8E24AA),
    route: AppRoutes.studentMenuAchievementAwards,
  ),
  _StudentMenuEntry(
    icon: Icons.payments,
    label: 'Fee Information',
    color: Color(0xFF9AAF00),
    route: AppRoutes.studentMenuFeeInformation,
  ),
  _StudentMenuEntry(
    icon: Icons.checkroom,
    label: 'Size & Uniform',
    color: Color(0xFF2196F3),
    route: AppRoutes.studentMenuSizeUniformOrdering,
  ),
  _StudentMenuEntry(
    icon: Icons.medical_services,
    label: 'Medical',
    color: Color(0xFF90A4AE),
    route: AppRoutes.studentMenuMedical,
  ),
  _StudentMenuEntry(
    icon: Icons.folder,
    label: 'Student Resources',
    color: Color(0xFFD84315),
    route: AppRoutes.studentMenuStudentResources,
  ),
  _StudentMenuEntry(
    icon: Icons.assignment_turned_in,
    label: 'PTM Status',
    color: Color(0xFF0D47A1),
    route: AppRoutes.studentMenuPtmStatus,
  ),
];

class _StudentMenuEntry {
  const _StudentMenuEntry({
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

class _LegacyMenuItem {
  const _LegacyMenuItem(this.icon, this.label, this.color, this.onTap);

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.name,
    required this.studentId,
    required this.admissionNumber,
    required this.group,
    required this.imageUrl,
    required this.imageBuilder,
  });

  final String name;
  final String studentId;
  final String admissionNumber;
  final String group;
  final String imageUrl;
  final Widget Function(String, {BoxFit fit, double? width, double? height})
  imageBuilder;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.divider),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 16,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              width: 76,
              height: 76,
              child: imageUrl.trim().isEmpty
                  ? Container(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.person,
                        size: 38,
                        color: AppColors.primary,
                      ),
                    )
                  : imageBuilder(
                      imageUrl,
                      width: 76,
                      height: 76,
                      fit: BoxFit.cover,
                    ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (name.trim().isNotEmpty)
                  Text(
                    name.trim(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryText,
                    ),
                  ),
                const SizedBox(height: 6),
                if (studentId.trim().isNotEmpty)
                  _ProfileDetail(label: 'Student ID', value: studentId),
                if (admissionNumber.trim().isNotEmpty)
                  _ProfileDetail(
                    label: 'Admission No.',
                    value: admissionNumber,
                  ),
                if (group.trim().isNotEmpty)
                  _ProfileDetail(label: 'Class', value: group),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileDetail extends StatelessWidget {
  const _ProfileDetail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 2),
    child: Text(
      '$label: $value',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryText),
    ),
  );
}

class _ProfileCardLoading extends StatelessWidget {
  const _ProfileCardLoading();

  @override
  Widget build(BuildContext context) => Container(
    height: 112,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.divider),
    ),
    child: const Row(
      children: [
        CircleAvatar(
          radius: 38,
          backgroundColor: Color(0xFFE8EAF0),
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
        SizedBox(width: 16),
        Expanded(child: LinearProgressIndicator()),
      ],
    ),
  );
}

class _ProfileCardMessage extends StatelessWidget {
  const _ProfileCardMessage({
    required this.message,
    this.onRetry,
    this.retryLabel = 'Retry student profile',
  });

  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.divider),
    ),
    child: Row(
      children: [
        const Icon(Icons.person_outline, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(child: Text(message)),
        if (onRetry != null)
          TextButton(onPressed: onRetry, child: Text(retryLabel)),
      ],
    ),
  );
}

class _StudentServiceCard extends StatelessWidget {
  const _StudentServiceCard({required this.entry, required this.onTap});

  final _StudentMenuEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    label: entry.label,
    button: true,
    onTap: onTap,
    child: ExcludeSemantics(
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 12,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: entry.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: Icon(entry.icon, size: 26, color: entry.color),
                ),
                const SizedBox(height: 10),
                Text(
                  entry.label,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    height: 1.15,
                    fontWeight: FontWeight.w500,
                    color: AppColors.primaryText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _StudentMenuTile extends StatelessWidget {
  const _StudentMenuTile({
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
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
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
          child: Icon(icon, size: 16, color: Colors.white),
        ),
        const SizedBox(height: 4),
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
        ),
      ],
    ),
  );
}
