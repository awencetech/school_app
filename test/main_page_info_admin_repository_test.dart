import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:school_app/services/main_page_info_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'admin grade fetch requires auth and preserves grade field presence',
    () async {
      SharedPreferences.setMockInitialValues({
        'auth_user_token': 'admin-token',
      });
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/mainpage-info');
        expect(request.headers['authorization'], 'Bearer admin-token');
        return http.Response(
          jsonEncode({
            'gradePage': {
              'grade10': {
                'students': [
                  {'studentName': 'A Student', 'marks': '98'},
                ],
              },
            },
          }),
          200,
        );
      });

      final result = await MainPageInfoRepository(
        baseUrl: 'https://school-app.example',
        client: client,
      ).getAdminMainPageInfo();

      expect(result.hasGradePage, isTrue);
      expect(result.gradePage.grade10.students.single.studentName, 'A Student');
    },
  );

  test('admin grade fetch does not send a request without a token', () async {
    SharedPreferences.setMockInitialValues({});
    var requestSent = false;
    final repository = MainPageInfoRepository(
      baseUrl: 'https://school-app.example',
      client: MockClient((request) async {
        requestSent = true;
        return http.Response('{}', 200);
      }),
    );

    await expectLater(repository.getAdminMainPageInfo(), throwsStateError);

    expect(requestSent, isFalse);
  });

  test('grade update requires auth', () async {
    SharedPreferences.setMockInitialValues({});
    var requestSent = false;
    final repository = MainPageInfoRepository(
      baseUrl: 'https://school-app.example',
      client: MockClient((request) async {
        requestSent = true;
        return http.Response('{}', 200);
      }),
    );

    await expectLater(
      repository.updateGradePage({
        'grade10': {'students': []},
      }),
      throwsStateError,
    );

    expect(requestSent, isFalse);
  });

  test(
    'grade update sends admin auth and the existing grade page payload',
    () async {
      SharedPreferences.setMockInitialValues({
        'auth_user_token': 'admin-token',
      });
      final client = MockClient((request) async {
        expect(request.method, 'PUT');
        expect(request.url.path, '/api/mainpage-info/grades');
        expect(request.headers['authorization'], 'Bearer admin-token');
        expect(request.headers['content-type'], 'application/json');
        expect(jsonDecode(request.body), {
          'grade10': {'students': []},
        });
        return http.Response(
          jsonEncode({
            'gradePage': {
              'grade10': {'students': []},
            },
          }),
          200,
        );
      });

      final result =
          await MainPageInfoRepository(
            baseUrl: 'https://school-app.example',
            client: client,
          ).updateGradePage({
            'grade10': {'students': []},
          });

      expect(result.hasGradePage, isTrue);
    },
  );
}
