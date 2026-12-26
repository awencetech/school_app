import 'package:flutter/material.dart';

import '../../routes/app_routes.dart';
import '../../widgets/admin_bottom_nav.dart';

class AdminDetailPage extends StatelessWidget {
  const AdminDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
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
          child: Divider(height: 1, thickness: 1, color: Color(0xFFE3E8EF)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detail Page',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            _buildOptionItem(
              context,
              title: '1. Splash Screen',
              label: 'Splash Screen',
              icon: Icons.spa,
              color: const Color(0xFF4278D2),
              route: AppRoutes.adminMainEditSplashScreen,
            ),
            const SizedBox(height: 24),
            _buildOptionItem(
              context,
              title: '2. School Settings',
              label: 'School Settings',
              icon: Icons.school,
              color: const Color(0xFF139A72),
              route: AppRoutes.adminMainEditSchoolSettings,
            ),
            const SizedBox(height: 24),
            _buildOptionItem(
              context,
              title: '3. School Content Management',
              label: 'School Content Management',
              icon: Icons.library_books,
              color: const Color(0xFFE97822),
              route: AppRoutes.adminMainEditSchoolContent,
            ),
            const SizedBox(height: 24),
            _buildOptionItem(
              context,
              title: '4. Manage Grade Page',
              label: 'Manage Grade Page',
              icon: Icons.admin_panel_settings,
              color: const Color(0xFF8B51BA),
              route: AppRoutes.adminMainEditGradePage,
            ),
            const SizedBox(height: 24),
            _buildOptionItem(
              context,
              title: '5. Content Edit',
              label: 'Content Edit',
              icon: Icons.edit,
              color: const Color(0xFF4D80D9),
              route: AppRoutes.adminMainEditContentEdit,
            ),
            const SizedBox(height: 24),
            _buildOptionItem(
              context,
              title: '6. Support Page',
              label: 'Support Page',
              icon: Icons.support_agent,
              color: const Color(0xFF149E95),
              route: AppRoutes.adminMainEditSupportPage,
            ),
          ],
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

  Widget _buildOptionItem(
    BuildContext context, {
    required String title,
    required String label,
    required IconData icon,
    required Color color,
    required String route,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Color(0xFF26344F),
          ),
        ),
        const SizedBox(height: 8),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            onTap: () => Navigator.of(context).pushNamed(route),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              constraints: const BoxConstraints(minHeight: 64),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFE3E8EF)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.18),
                          blurRadius: 7,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(icon, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF26344F),
                      ),
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Color(0xFF8A96A8)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
