import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:school_app/generated/l10n/app_localizations.dart';
import 'package:school_app/models/management_member.dart';
import 'package:school_app/models/news_item.dart';
import 'package:school_app/models/staff_handbook.dart';
import 'package:school_app/models/sports_achievement_entry.dart';
import 'package:school_app/models/topper_entry.dart';
import 'package:school_app/routes/app_routes.dart';
import 'package:school_app/screens/admin/know_your_school_detail_page.dart';
import 'package:school_app/screens/admin/school_handbook_edit_page.dart';
import 'package:school_app/services/main_page_info_repository.dart';
import 'package:school_app/services/school_config_service.dart';
import 'package:school_app/services/staff_handbook_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeSchoolConfigService extends ChangeNotifier
    implements SchoolConfigService {
  _FakeSchoolConfigService({required this.saveResult});

  final bool saveResult;
  @override
  String websiteUrl = 'https://example.test';

  @override
  Future<bool> save({
    String? schoolName,
    String? dashboardHeaderName,
    String? quote,
    String? welcome,
    String? website,
    String? schoolMotto,
    String? sinceYear,
    String? logoBase64,
    bool clearLogo = false,
    String? bannerBase64,
    bool clearBanner = false,
    String? founderPhotoBase64,
    bool clearFounderPhoto = false,
    String? founderName,
    String? founderDesignation,
    String? founderVisionTitle,
    String? founderVisionDescription,
    int? founderOrder,
    String? secretaryPhotoBase64,
    bool clearSecretaryPhoto = false,
    String? secretaryName,
    String? secretaryDesignation,
    String? secretaryWelcomeTitle,
    String? secretaryWelcomeMessage,
    int? secretaryOrder,
    String? headmasterPhotoBase64,
    bool clearHeadmasterPhoto = false,
    String? headmasterName,
    String? headmasterDesignation,
    String? headmasterMessageTitle,
    String? headmasterMessage,
    int? headmasterOrder,
    List<ManagementMember>? managementMembers,
    List<NewsItem>? importantNews,
    List<SportsAchievementEntry>? sportsAchievements,
    List<TopperEntry>? gradeXTopper,
    List<TopperEntry>? gradeXIITopper,
    String? address,
    String? phone,
    String? alternatePhone,
    String? email,
    String? googleMapLink,
    String? facebook,
    String? instagram,
    String? youtube,
    String? twitter,
    String? linkedIn,
    List<String>? runningItems,
    String? posterBase64,
    String? posterUrl,
    bool clearPoster = false,
    String? gradePageBannerBase64,
    bool clearGradePageBanner = false,
    bool updateOnlySchoolContent = false,
  }) async {
    if (website != null && saveResult) {
      websiteUrl = website;
    }
    return saveResult;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FailingStaffHandbookService extends StaffHandbookService {
  int loadAttempts = 0;
  int saveAttempts = 0;

  @override
  Future<StaffHandbook> getHandbook() async {
    loadAttempts++;
    throw StateError('Unavailable');
  }

  @override
  Future<StaffHandbook> save(StaffHandbook handbook) async {
    saveAttempts++;
    return handbook;
  }
}

class _SuccessfulStaffHandbookService extends StaffHandbookService {
  int saveAttempts = 0;
  StaffHandbook? savedHandbook;

  @override
  Future<StaffHandbook> getHandbook() async => StaffHandbook(
    id: 'handbook-1',
    schoolId: StaffHandbookService.schoolId,
    sections: [
      HandbookSection(
        heading: 'Introduction',
        subSections: [
          HandbookSubSection(subHeading: 'Welcome', content: 'Welcome content'),
        ],
      ),
    ],
  );

  @override
  Future<StaffHandbook> save(StaffHandbook handbook) async {
    saveAttempts++;
    savedHandbook = handbook;
    return handbook;
  }
}

Widget _editorApp({
  required String routeName,
  required Widget page,
  bool allowEditing = true,
}) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  initialRoute: 'test-editor',
  onGenerateRoute: (settings) => MaterialPageRoute<void>(
    settings: RouteSettings(
      name: routeName,
      arguments: allowEditing ? const KnowYourSchoolEditContext() : null,
    ),
    builder: (_) => page,
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('failed website save preserves the existing local website', () async {
    SharedPreferences.setMockInitialValues({
      'auth_user_token': 'admin-token',
      'school_website_url': 'https://existing.test',
    });
    final repository = MainPageInfoRepository(
      baseUrl: 'https://school-app.example',
      client: MockClient((request) async {
        if (request.method == 'GET') {
          return http.Response(
            jsonEncode({
              'schoolSettings': {'schoolWebsite': 'https://existing.test'},
            }),
            200,
          );
        }
        return http.Response('Unable to save', 500);
      }),
    );
    final config = SchoolConfigService(repository: repository);
    addTearDown(config.dispose);

    for (var i = 0; i < 20 && config.isRunningContentLoading; i++) {
      await Future<void>.delayed(Duration.zero);
    }

    final saved = await config.save(website: 'https://replacement.test');

    expect(saved, isFalse);
    expect(config.websiteUrl, 'https://existing.test');
    expect(
      await SharedPreferences.getInstance().then(
        (preferences) => preferences.getString('school_website_url'),
      ),
      'https://existing.test',
    );
  });

  testWidgets('website save reports failure when the backend save fails', (
    tester,
  ) async {
    final config = _FakeSchoolConfigService(saveResult: false);

    await tester.pumpWidget(
      ChangeNotifierProvider<SchoolConfigService>.value(
        value: config,
        child: _editorApp(
          routeName: AppRoutes.adminKnowYourSchoolWebsiteEdit,
          page: const KnowYourSchoolDetailPage(
            title: 'Website',
            icon: Icons.language,
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'https://example.test');
    await tester.tap(find.text('Save website link'));
    await tester.pumpAndSettle();

    expect(
      find.text('Unable to save the website link. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('Website link saved successfully.'), findsNothing);
    expect(config.websiteUrl, 'https://example.test');
  });

  testWidgets('website route is view-only without edit context', (
    tester,
  ) async {
    final config = _FakeSchoolConfigService(saveResult: true);

    await tester.pumpWidget(
      ChangeNotifierProvider<SchoolConfigService>.value(
        value: config,
        child: _editorApp(
          routeName: AppRoutes.adminKnowYourSchoolWebsiteEdit,
          page: const KnowYourSchoolDetailPage(
            title: 'Website',
            icon: Icons.language,
          ),
          allowEditing: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Save website link'), findsNothing);
    expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isTrue);
  });

  testWidgets('handbook save stays disabled after initial load failure', (
    tester,
  ) async {
    final service = _FailingStaffHandbookService();

    await tester.pumpWidget(
      _editorApp(
        routeName: AppRoutes.adminKnowYourSchoolSchoolHandbookEdit,
        page: SchoolHandbookEditPage(service: service),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(
      find.text('Handbook data is temporarily unavailable.'),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);

    final saveButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Save Changes'),
    );
    expect(saveButton.onPressed, isNull);
    expect(service.saveAttempts, 0);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(service.loadAttempts, 2);
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Save Changes'),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('deleting a handbook section persists and reports success', (
    tester,
  ) async {
    final service = _SuccessfulStaffHandbookService();

    await tester.pumpWidget(
      _editorApp(
        routeName: AppRoutes.adminKnowYourSchoolSchoolHandbookEdit,
        page: SchoolHandbookEditPage(service: service),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(service.saveAttempts, 1);
    expect(service.savedHandbook?.sections, isEmpty);
    expect(find.text('Introduction'), findsNothing);
    expect(find.text('Section deleted successfully!'), findsOneWidget);
  });

  testWidgets('handbook stays view-only without the menu edit context', (
    tester,
  ) async {
    final service = _SuccessfulStaffHandbookService();

    await tester.pumpWidget(
      _editorApp(
        routeName: AppRoutes.adminKnowYourSchoolSchoolHandbookEdit,
        page: SchoolHandbookEditPage(service: service),
        allowEditing: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Introduction'), findsOneWidget);
    expect(find.text('Edit'), findsNothing);
    expect(find.text('Delete'), findsNothing);
    expect(find.text('Add Section'), findsNothing);
    expect(find.text('Save Changes'), findsNothing);
  });
}
