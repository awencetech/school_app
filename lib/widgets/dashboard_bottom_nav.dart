import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'adaptive_role_shell.dart';
import 'logout_confirmation_dialog.dart';

/// Reusable bottom navigation used inside the dashboard sections only.
class ReusableBottomNavigationBar extends StatelessWidget {
  const ReusableBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onItemSelected,
    required this.items,
    this.logoutCancelLabel,
  });

  final int currentIndex;
  final ValueChanged<int> onItemSelected;
  final List<BottomNavigationBarItem> items;
  final String? logoutCancelLabel;

  @override
  Widget build(BuildContext context) {
    if (RoleDesktopMode.isEnabled(context)) return const SizedBox.shrink();

    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      backgroundColor: const Color(0xFF333856),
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
      currentIndex: currentIndex,
      onTap: (index) async {
        if (index == 4) {
          await confirmAndLogout(context, cancelLabel: logoutCancelLabel);
          return;
        }
        onItemSelected(index);
      },
      items: items,
    );
  }
}
