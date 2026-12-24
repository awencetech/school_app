import 'package:flutter/material.dart';

import '../routes/app_routes.dart';
import '../theme/app_colors.dart';

class QuickAccessAppBar extends StatelessWidget implements PreferredSizeWidget {
  const QuickAccessAppBar({
    super.key,
    required this.title,
    this.actions = const [],
    this.onBack,
  });

  final String title;
  final List<Widget> actions;
  final VoidCallback? onBack;

  @override
  Size get preferredSize => const Size.fromHeight(45);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.topBar,
      foregroundColor: AppColors.white,
      centerTitle: true,
      toolbarHeight: 45,
      elevation: 2,
      automaticallyImplyLeading: false,
      title: Text(
        title,
        style: const TextStyle(color: AppColors.white, fontSize: 15),
      ),
      actions: actions,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.white, size: 20),
        onPressed:
            onBack ??
            () => navigateBack(
              context,
              fallbackRoute: AppRoutes.studentDashboard,
            ),
      ),
    );
  }
}
