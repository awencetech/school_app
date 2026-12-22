import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../routes/app_routes.dart';
import '../theme/app_colors.dart';
import 'admin_bottom_nav.dart';

const _knowYourSchoolEditRoutes = <String>{
  AppRoutes.adminKnowYourSchoolWebsiteEdit,
  AppRoutes.adminKnowYourSchoolSchoolHandbookEdit,
  AppRoutes.adminKnowYourSchoolEventsCelebrationEdit,
  AppRoutes.adminKnowYourSchoolEventsCelebrationEditAddEvent,
  AppRoutes.adminKnowYourSchoolEventsCelebrationEditEditEvent,
  AppRoutes.adminKnowYourSchoolSchoolResourcesEdit,
  AppRoutes.adminKnowYourSchoolNewsletterEdit,
  AppRoutes.adminKnowYourSchoolAnnouncementEdit,
  AppRoutes.adminKnowYourSchoolDemographyEdit,
  AppRoutes.adminKnowYourSchoolFacebookEdit,
  AppRoutes.adminKnowYourSchoolYoutubeEdit,
  AppRoutes.adminKnowYourSchoolWhatsappEdit,
  AppRoutes.adminKnowYourSchoolInstagramEdit,
  AppRoutes.adminKnowYourSchoolLibraryEdit,
};

bool canEditKnowYourSchool(BuildContext context) {
  final route = ModalRoute.of(context);
  return route?.settings.arguments is KnowYourSchoolEditContext &&
      _knowYourSchoolEditRoutes.contains(route?.settings.name);
}

class KnowYourSchoolEditorShell extends StatelessWidget {
  const KnowYourSchoolEditorShell({
    super.key,
    required this.title,
    required this.icon,
    required this.description,
    required this.body,
    this.bottomSheet,
  });

  final String title;
  final IconData icon;
  final String description;
  final Widget body;
  final Widget? bottomSheet;

  @override
  Widget build(BuildContext context) {
    final routeName = ModalRoute.of(context)?.settings.name ?? '';
    final showAdminIcons = routeName.startsWith(AppRoutes.adminKnowYourSchool);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7FAFC),
        foregroundColor: const Color(0xFF26344F),
        elevation: 0,
        toolbarHeight: 56,
        centerTitle: true,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: Color(0xFFE3E8EF)),
        ),
        leading: IconButton(
          onPressed: () => navigateBack(context),
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
        ),
        title: Text(
          title,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final horizontalPadding = constraints.maxWidth >= 720 ? 28.0 : 16.0;
            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    18,
                    horizontalPadding,
                    12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _EditorHeader(
                        showIcon: showAdminIcons,
                        icon: icon,
                        title: title,
                        description: description,
                      ),
                      const SizedBox(height: 18),
                      Expanded(child: body),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: showAdminIcons
          ? AdminBottomNavigationBar(
              currentIndex: 0,
              onItemSelected: (index) {
                if (index == 0) {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    AppRoutes.adminDashboard,
                    (route) => false,
                  );
                }
              },
            )
          : null,
      bottomSheet: showAdminIcons ? bottomSheet : null,
    );
  }
}

class EditorSurface extends StatelessWidget {
  const EditorSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A1F2937),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      padding: padding,
      child: child,
    );
  }
}

class EditorActionBar extends StatelessWidget {
  const EditorActionBar({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: Row(
          children: [
            for (var index = 0; index < children.length; index++) ...[
              if (index > 0) const SizedBox(width: 12),
              Expanded(child: SizedBox(height: 44, child: children[index])),
            ],
          ],
        ),
      ),
    );
  }
}

class _EditorHeader extends StatelessWidget {
  const _EditorHeader({
    required this.showIcon,
    required this.icon,
    required this.title,
    required this.description,
  });

  final bool showIcon;
  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF26344F), Color(0xFF20709C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showIcon)
            SizedBox(
              width: 46,
              height: 46,
              child: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, size: 22, color: AppColors.white),
              ),
            ),
          if (showIcon) const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    height: 1.45,
                    color: AppColors.white.withValues(alpha: 0.82),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
