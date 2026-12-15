import 'package:flutter/material.dart';

import '../../generated/l10n/app_localizations.dart';
import '../../models/group.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../widgets/navigation/app_bottom_navigation.dart';

class StudentGroupInfoPage extends StatelessWidget {
  const StudentGroupInfoPage({super.key, required this.group});

  final Group group;

  @override
  Widget build(BuildContext context) {
    final details = <(String, String)>[
      ('Type', group.type),
      ('Description', group.description),
      ('Status', group.status),
      ('Year', group.year),
    ].where((detail) => detail.$2.trim().isNotEmpty);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Group Info'),
        backgroundColor: AppColors.topBar,
        foregroundColor: AppColors.white,
        leading: IconButton(
          onPressed: () => navigateBack(
            context,
            fallbackRoute: AppRoutes.studentMoreOptions,
          ),
          icon: const Icon(Icons.arrow_back_ios_new),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(group.name, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          for (final (label, value) in details)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(label),
              subtitle: Text(value),
            ),
        ],
      ),
      bottomNavigationBar: const AppBottomNavigation(),
    );
  }
}

class StudentMoreOptionsContextUnavailablePage extends StatelessWidget {
  const StudentMoreOptionsContextUnavailablePage({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Group Info'),
        backgroundColor: AppColors.topBar,
        foregroundColor: AppColors.white,
        leading: IconButton(
          onPressed: () => navigateBack(
            context,
            fallbackRoute: AppRoutes.studentMoreOptions,
          ),
          icon: const Icon(Icons.arrow_back_ios_new),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            localizations.studentGroupContextUnavailable,
            textAlign: TextAlign.center,
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(),
    );
  }
}
