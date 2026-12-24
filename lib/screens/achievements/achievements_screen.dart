import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/school_config_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/cards/achievement_image_size.dart';
import '../../widgets/cards/student_achievement_card.dart';
import '../../widgets/cards/sports_achievement_card.dart';

/// Achievements tab screen showing academic and sports highlights.
class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: _AchievementsBody(),
        ),
      ),
    );
  }
}

class _AchievementsBody extends StatelessWidget {
  const _AchievementsBody();

  @override
  Widget build(BuildContext context) {
    final config = context.watch<SchoolConfigService>();
    final gradeXStudents = config.gradeXTopper;
    final gradeXIIStudents = config.gradeXIITopper;
    final sports = config.sportsAchievements;
    final showEmptyState =
        !config.isAchievementsLoading && !config.hasAchievementsLoadError;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        if (config.isAchievementsLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(child: CircularProgressIndicator()),
          ),
        if (config.hasAchievementsLoadError)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                Text(
                  config.isGradePageUnavailable
                      ? 'Grade achievement data is currently unavailable.'
                      : 'Unable to load achievements. Check your connection and try again.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: config.retryAchievementsLoad,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Text(
                'Grade X',
                style: AppTextStyles.sectionTitle.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (gradeXStudents.isEmpty)
              showEmptyState
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text('No Grade X toppers added yet.'),
                      ),
                    )
                  : const SizedBox.shrink()
            else
              _studentGrid(
                itemCount: gradeXStudents.length,
                itemBuilder: (context, index) {
                  final student = gradeXStudents[index];
                  return StudentAchievementCard(
                    image: student.photoBase64,
                    studentName: student.studentName,
                    marks: student.marks,
                    fit: BoxFit.contain,
                  );
                },
              ),
          ],
        ),
        const SizedBox(height: 20),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Text(
                'Grade XII',
                style: AppTextStyles.sectionTitle.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (gradeXIIStudents.isEmpty)
              showEmptyState
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text('No Grade XII toppers added yet.'),
                      ),
                    )
                  : const SizedBox.shrink()
            else
              _studentGrid(
                itemCount: gradeXIIStudents.length,
                itemBuilder: (context, index) {
                  final student = gradeXIIStudents[index];
                  return StudentAchievementCard(
                    image: student.photoBase64,
                    studentName: student.studentName,
                    marks: student.marks,
                    fit: BoxFit.contain,
                  );
                },
              ),
          ],
        ),
        const SizedBox(height: 20),
        Center(
          child: Text(
            'Sports Achievements',
            style: AppTextStyles.sectionTitle.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (sports.isEmpty)
          showEmptyState
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('No sports achievements added yet.'),
                )
              : const SizedBox.shrink()
        else
          ...sports.map(
            (achievement) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SportsAchievementCard(
                image: achievement.imageBase64,
                title: achievement.studentName,
                description: achievement.description,
              ),
            ),
          ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _studentGrid({
    required int itemCount,
    required IndexedWidgetBuilder itemBuilder,
  }) => LayoutBuilder(
    builder: (context, constraints) {
      final imageSide = achievementImageSideForGrid(constraints.maxWidth);
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 12,
          mainAxisSpacing: 16,
          mainAxisExtent: imageSide + 68,
        ),
        itemCount: itemCount,
        itemBuilder: itemBuilder,
      );
    },
  );
}
