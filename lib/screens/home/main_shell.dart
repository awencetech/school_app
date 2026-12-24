import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/app_state.dart';
import '../../services/school_config_service.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/appbar/custom_app_bar.dart';
import '../../widgets/desktop_role_dashboard.dart';
import '../../widgets/navigation/app_bottom_navigation.dart';
import '../achievements/achievements_screen.dart';
import '../login/login_screen.dart';
import '../school/school_screen.dart';
import '../support/support_screen.dart';
import 'home_screen.dart';

/// Main scaffold hosting the bottom navigation pages.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, child) {
        final isDesktopWeb = kIsWeb && MediaQuery.sizeOf(context).width >= 768;
        final showAppBar = isDesktopWeb || state.bottomNavIndex != 4;

        final schoolConfig = context.watch<SchoolConfigService>();
        final appBarTitle = isDesktopWeb
            ? 'MMHSS'
            : state.bottomNavIndex == 2
            ? 'Exploit'
            : schoolConfig.schoolName;

        final pages = IndexedStack(
          index: state.bottomNavIndex,
          children: [
            const HomeScreen(),
            const SchoolScreen(),
            const AchievementsScreen(),
            const SupportScreen(),
            LoginScreen(showHeader: !isDesktopWeb),
          ],
        );
        final mainPageContent = DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(3),
              bottomRight: Radius.circular(3),
            ),
            border: Border(
              right: BorderSide(
                color: Color(0xFF707070),
                width: 6,
                strokeAlign: BorderSide.strokeAlignInside,
              ),
            ),
          ),
          child: pages,
        );

        return Scaffold(
          appBar: showAppBar
              ? CustomAppBar(
                  title: appBarTitle,
                  centerTitle: isDesktopWeb,
                  toolbarHeight: isDesktopWeb ? 76 : 56,
                  titleStyle: isDesktopWeb
                      ? AppTextStyles.appTitle.copyWith(
                          fontSize: 26,
                          fontWeight: FontWeight.w600,
                        )
                      : null,
                )
              : null,
          body: isDesktopWeb
              ? ResponsiveRoleDashboardLayout(
                  desktop: true,
                  leftPanel: SafeArea(
                    child: state.bottomNavIndex == 4
                        ? SizedBox.expand(child: mainPageContent)
                        : mainPageContent,
                  ),
                  rightPanel: state.bottomNavIndex == 4
                      ? const SizedBox.expand(
                          key: ValueKey('desktop-login-empty-panel'),
                        )
                      : const _ComingSoonPanel(),
                )
              : SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [Expanded(child: mainPageContent)],
                  ),
                ),
          bottomNavigationBar: const AppBottomNavigation(
            lastItemOpensLogin: true,
          ),
        );
      },
    );
  }
}

class _ComingSoonPanel extends StatelessWidget {
  const _ComingSoonPanel();

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: Color(0xFFF3F5F8),
    child: Center(
      child: Text(
        'Coming Soon',
        style: TextStyle(
          color: Color(0xFF727D8E),
          fontSize: 22,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
  );
}
