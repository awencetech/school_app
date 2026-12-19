import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../generated/l10n/app_localizations.dart';
import '../services/user_menu_state.dart';
import 'adaptive_role_shell.dart';
import 'logout_confirmation_dialog.dart';

/// Shared footer navigation for the admin dashboard section only.
/// Manages the User button popup menu with proper toggle behavior.
class AdminBottomNavigationBar extends StatelessWidget {
  const AdminBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onItemSelected,
    this.desktopDashboard = false,
  });

  final int currentIndex;
  final ValueChanged<int> onItemSelected;
  final bool desktopDashboard;

  @override
  Widget build(BuildContext context) {
    if (RoleDesktopMode.isEnabled(context) && !desktopDashboard) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: desktopDashboard ? 68 : null,
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: desktopDashboard
            ? const Color(0xFF303956)
            : const Color(0xFF333856),
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white.withValues(alpha: 0.8),
        selectedFontSize: 9,
        unselectedFontSize: 9,
        selectedLabelStyle: GoogleFonts.poppins(
          fontSize: 9,
          fontWeight: FontWeight.w500,
        ),
        unselectedLabelStyle: GoogleFonts.poppins(
          fontSize: 9,
          fontWeight: FontWeight.w400,
        ),
        elevation: 0,
        iconSize: desktopDashboard ? 19 : 22,
        currentIndex: currentIndex,
        onTap: (index) async {
          // User button: toggle menu instead of navigating
          if (index == 1) {
            context.read<UserMenuState>().toggle();
            return;
          }

          // Logout button
          if (index == 4) {
            context.read<UserMenuState>().close();
            await confirmAndLogout(context);
            return;
          }

          // Other buttons
          context.read<UserMenuState>().close();
          onItemSelected(index);
        },
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home),
            label: l10n.home,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person),
            label: l10n.user,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.info),
            label: l10n.help,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.help),
            label: l10n.support,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.logout),
            label: l10n.logout,
          ),
        ],
      ),
    );
  }
}
