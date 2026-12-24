const double maxAchievementImageSide = 156;

double achievementImageSideForCell(double width) =>
    width.clamp(1.0, maxAchievementImageSide).toDouble();

double achievementImageSideForGrid(double width) =>
    achievementImageSideForCell((width - 24) / 3);
