import 'package:flutter/material.dart';

import '../../generated/l10n/app_localizations.dart';
import '../../routes/app_routes.dart';
import '../../widgets/navigation/app_bottom_navigation.dart';

class StudentMedicalPage extends StatelessWidget {
  const StudentMedicalPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    return Scaffold(
      appBar: AppBar(
        title: const Text('MMHS'),
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => navigateBack(context),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n?.studentMedicalUnavailable ??
                'Student medical information is not available through this app.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(),
    );
  }
}

class StudentMedicalSummaryPage extends StatelessWidget {
  const StudentMedicalSummaryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medical Summary'),
        leading: IconButton(
          onPressed: () => navigateBack(context),
          icon: const Icon(Icons.close),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            Localizations.of<AppLocalizations>(
                  context,
                  AppLocalizations,
                )?.studentMedicalUnavailable ??
                'Student medical information is not available through this app.',
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(),
    );
  }
}
