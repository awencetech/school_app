import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:school_app/services/admin_message_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'auth_user_token': 'message-api-token',
    });
  });

  test(
    'message like, comments read, and comment post use authenticated APIs',
    () async {
      final requests = <http.Request>[];
      final client = MockClient((request) async {
        requests.add(request);
        expect(request.headers['authorization'], 'Bearer message-api-token');
        if (request.url.path.endsWith('/like')) {
          return http.Response(
            jsonEncode({
              'liked': true,
              'likeCount': 1,
              'likes': ['user-1'],
            }),
            200,
          );
        }
        if (request.method == 'PATCH') {
          return http.Response(jsonEncode({'success': true}), 200);
        }
        if (request.method == 'GET') {
          return http.Response(
            jsonEncode([
              {'id': 'comment-1', 'name': 'Reader', 'text': 'Earlier comment'},
            ]),
            200,
          );
        }
        expect(jsonDecode(request.body), {'text': 'New comment'});
        return http.Response(
          jsonEncode({
            'id': 'comment-2',
            'name': 'Reader',
            'text': 'New comment',
          }),
          201,
        );
      });
      final service = AdminMessageService(
        baseUrl: 'https://school-app.example',
        interactionClient: client,
      );

      final like = await service.toggleMessageLike('message-1');
      final comments = await service.getMessageComments('message-1');
      final posted = await service.postMessageComment(
        'message-1',
        text: 'New comment',
      );
      await service.markMessageRead('message-1');

      expect(like['liked'], isTrue);
      expect(comments.single.name, 'Reader');
      expect(comments.single.text, 'Earlier comment');
      expect(posted.id, 'comment-2');
      expect(requests.map((request) => request.url.path), [
        '/api/messages/message-1/like',
        '/api/messages/message-1/comments',
        '/api/messages/message-1/comments',
        '/api/messages/message-1/read',
      ]);
    },
  );
}
