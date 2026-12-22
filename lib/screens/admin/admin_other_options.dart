import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../routes/app_routes.dart';
// kept minimal: no direct screen imports required for this page
import '../../widgets/admin_bottom_nav.dart';
import '../../widgets/adaptive_role_shell.dart';

class AdminOtherOptions extends StatefulWidget {
  const AdminOtherOptions({super.key});

  @override
  State<AdminOtherOptions> createState() => _AdminOtherOptionsState();
}

class _AdminOtherOptionsState extends State<AdminOtherOptions> {
  @override
  Widget build(BuildContext context) {
    final desktopWeb = kIsWeb && RoleDesktopMode.isDesktop(context);
    return Scaffold(
      appBar: desktopWeb
          ? null
          : AppBar(
              backgroundColor: const Color(0xFFF7FAFC),
              foregroundColor: const Color(0xFF26344F),
              elevation: 0,
              toolbarHeight: 56,
              centerTitle: true,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.of(context).pop(),
              ),
              title: const Text(
                'Other Options',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              bottom: const PreferredSize(
                preferredSize: Size.fromHeight(1),
                child: Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFE3E8EF),
                ),
              ),
            ),
      body: Padding(
        padding: EdgeInsets.all(desktopWeb ? 28 : 16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final crossAxisCount = desktopWeb
                ? (width / 200).floor().clamp(4, 6).toInt()
                : width < 600
                ? 3
                : 4;

            final features = [
              {'label': 'main edit', 'icon': Icons.dashboard_outlined},
              {'label': 'Add IDs', 'icon': Icons.add_circle_outline},
              {'label': 'Know Your School', 'icon': Icons.school_outlined},
              {'label': 'Student', 'icon': Icons.people_outline},
              {'label': 'Staff', 'icon': Icons.badge_outlined},
              {'label': 'Staff Resource', 'icon': Icons.folder_shared_outlined},
              {
                'label': 'Staff Access',
                'icon': Icons.admin_panel_settings_outlined,
              },
            ];

            return GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: desktopWeb ? 16 : 12,
                mainAxisSpacing: desktopWeb ? 16 : 12,
                childAspectRatio: desktopWeb ? 1.35 : 0.92,
              ),
              itemCount: features.length,
              itemBuilder: (context, index) {
                final item = features[index];
                return InkWell(
                  onTap: () {
                    if (index == 0) {
                      Navigator.of(context).pushNamed(AppRoutes.adminMainEdit);
                    } else if (index == 1) {
                      Navigator.of(context).pushNamed(AppRoutes.adminAdd);
                    } else if (index == 2) {
                      Navigator.of(
                        context,
                      ).pushNamed(AppRoutes.adminKnowYourSchool);
                    } else if (index == 3) {
                      Navigator.of(
                        context,
                      ).pushNamed(AppRoutes.adminStudentOptions);
                    } else if (index == 4) {
                      Navigator.of(
                        context,
                      ).pushNamed(AppRoutes.adminStaffOptions);
                    } else if (index == 5) {
                      Navigator.of(
                        context,
                      ).pushNamed(AppRoutes.adminOtherStaffResource);
                    } else if (index == 6) {
                      Navigator.of(
                        context,
                      ).pushNamed(AppRoutes.adminStaffAccess);
                    }
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: const [
                            Color(0xFF4278D2),
                            Color(0xFF139A72),
                            Color(0xFFE97822),
                            Color(0xFF8B51BA),
                            Color(0xFF4D80D9),
                            Color(0xFF149E95),
                            Color(0xFF6B778D),
                          ][index % 7],
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: const [
                                Color(0xFF4278D2),
                                Color(0xFF139A72),
                                Color(0xFFE97822),
                                Color(0xFF8B51BA),
                                Color(0xFF4D80D9),
                                Color(0xFF149E95),
                                Color(0xFF6B778D),
                              ][index % 7]
                                  .withValues(alpha: 0.22),
                              blurRadius: 7,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          item['icon'] as IconData,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item['label'] as String,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                            color: Color(0xFF26344F),
                          ),
                        ),
                      ],
                    ),
                );
              },
            );
          },
        ),
      ),
      bottomNavigationBar: AdminBottomNavigationBar(
        currentIndex: 0,
        onItemSelected: (index) {
          switch (index) {
            case 0:
              Navigator.of(context).pushNamedAndRemoveUntil(
                AppRoutes.adminDashboard,
                (route) => false,
              );
              break;
            case 1:
              Navigator.of(context).pushNamed(AppRoutes.adminDashboard);
              break;
            case 2:
              Navigator.of(context).pushNamedAndRemoveUntil(
                AppRoutes.adminDashboard,
                (route) => false,
              );
              break;
            case 3:
              Navigator.of(context).pushNamed(AppRoutes.supportQuery);
              break;
            case 4:
              Navigator.of(
                context,
              ).pushNamedAndRemoveUntil(AppRoutes.main, (route) => false);
              break;
          }
        },
      ),
    );
  }
}
