import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:school_app/services/user_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'login sends the backend identifier and exact password JSON fields',
    () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/login');
        expect(request.headers['content-type'], 'application/json');
        expect(jsonDecode(request.body), {
          'identifier': 'fixture-user@example.test',
          'password': '  fixture password  ',
        });

        return http.Response(
          jsonEncode({
            'success': true,
            'token': 'fixture-token',
            'user': {
              'userId': 'fixture-user',
              'email': 'fixture-user@example.test',
              'role': 'student',
            },
          }),
          200,
        );
      });
      final service = UserService(
        baseUrl: 'https://school-app.example',
        client: client,
      );

      final user = await service.login(
        identifier: 'fixture-user@example.test',
        password: '  fixture password  ',
      );

      expect(user.userId, 'fixture-user');
      expect(user.role, 'student');
      expect(user.token, 'fixture-token');
    },
  );
}
