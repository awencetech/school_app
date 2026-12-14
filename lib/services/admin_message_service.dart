import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/admin_message.dart';
import '../models/group.dart';
import 'api_http_client.dart';
import 'auth_headers.dart';
import '../config/api_config.dart';

class AdminMessageService {
  AdminMessageService({String? baseUrl, http.Client? interactionClient})
    : _baseUrl = baseUrl ?? _resolveBaseUrl(),
      _interactionClient = interactionClient ?? ApiHttpClient.shared;

  final String _baseUrl;
  final http.Client _interactionClient;

  static String _resolveBaseUrl() => ApiConfig.baseUrl;

  Uri _uri(String path) => Uri.parse('$_baseUrl$path');

  Future<void> createMessage({
    required String subject,
    required String message,
    required String messageType,
    required bool sendToStudents,
    required bool sendToStaff,
    String? groupId,
    String? groupName,
    String recipientUsername = '',
  }) async {
    final response = await http
        .post(
          _uri('/api/messages/admin'),
          headers: await AuthHeaders.json(),
          body: jsonEncode({
            'subject': subject,
            'message': message,
            'messageType': messageType,
            'sendToStudents': sendToStudents,
            'sendToStaff': sendToStaff,
            'groupId': groupId,
            'groupName': groupName ?? 'All Groups',
            'recipientUsername': recipientUsername,
          }),
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Unable to send message');
    }
  }

  Future<void> createStaffMessage({
    required String subject,
    required String message,
    required String groupName,
    String recipientUsername = '',
    String recipientRole = '',
  }) async {
    final response = await http
        .post(
          _uri('/api/messages/staff'),
          headers: await AuthHeaders.json(),
          body: jsonEncode({
            'subject': subject,
            'message': message,
            'groupName': groupName,
            'recipientId': recipientUsername,
            'recipientUsername': recipientUsername,
            'recipientRole': recipientRole,
            'messageType': 'General',
          }),
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final payload = jsonDecode(response.body);
      throw Exception(
        payload is Map
            ? payload['message'] ?? 'Unable to send message.'
            : 'Unable to send message.',
      );
    }
    final payload = jsonDecode(response.body);
    if (payload is! Map || payload['success'] != true) {
      throw Exception('Message was not confirmed by the server.');
    }
  }

  Future<void> createStudentMessage({
    String groupId = '',
    String groupName = '',
    required String subject,
    required String message,
    String messageType = 'General',
    String recipientUsername = '',
    String recipientRole = 'staff',
  }) async {
    final response = await http
        .post(
          _uri('/api/messages/student-message'),
          headers: await AuthHeaders.json(),
          body: jsonEncode({
            'groupId': groupId,
            'groupName': groupName,
            'subject': subject,
            'message': message,
            'messageType': messageType,
            'recipientId': recipientUsername,
            'recipientUsername': recipientUsername,
            'recipientRole': recipientRole,
          }),
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final payload = jsonDecode(response.body);
      final detail = payload is Map ? payload['message'] : null;
      throw Exception(detail?.toString() ?? 'Unable to send message.');
    }
    final payload = jsonDecode(response.body);
    if (payload is! Map ||
        payload['success'] != true ||
        payload['data'] is! Map) {
      throw Exception('Message was not confirmed by the server.');
    }
  }

  Future<List<AdminMessage>> getStudentMessages() async {
    final response = await http
        .get(_uri('/api/messages/inbox'), headers: await AuthHeaders.bearer())
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) throw Exception('Unable to load messages');
    final payload = jsonDecode(response.body);
    final values = payload is Map ? payload['data'] : payload;
    if (values is! List) return [];
    return values
        .whereType<Map>()
        .map((item) => AdminMessage.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<List<AdminMessage>> getMessagesForRole(String role) async {
    final response = await http
        .get(_uri('/api/messages/inbox'), headers: await AuthHeaders.bearer())
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) throw Exception('Unable to load messages');
    final payload = jsonDecode(response.body);
    final values = payload is Map ? payload['data'] : payload;
    if (values is! List) return [];
    return values
        .whereType<Map>()
        .map((item) => AdminMessage.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<List<Group>> getGroups() async {
    final response = await http
        .get(_uri('/api/groups'), headers: await AuthHeaders.bearer())
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) throw Exception('Unable to load groups');
    final values = jsonDecode(response.body);
    if (values is! List) return [];
    return values
        .whereType<Map>()
        .map((item) => Group.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<Map<String, dynamic>> toggleMessageLike(String id) async {
    final uri = _uri('/api/messages/${Uri.encodeComponent(id)}/like');
    final response = await _interactionClient
        .post(uri, headers: await AuthHeaders.requiredBearer())
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw Exception('Unable to update like.');
    }
    final payload = jsonDecode(response.body);
    if (payload is Map<String, dynamic>) return payload;
    if (payload is Map) return Map<String, dynamic>.from(payload);
    throw const FormatException('Invalid like response.');
  }

  Future<void> markMessageRead(String id) async {
    final uri = _uri('/api/messages/${Uri.encodeComponent(id)}/read');
    final response = await _interactionClient
        .patch(uri, headers: await AuthHeaders.requiredBearer())
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw Exception('Unable to mark notification as read.');
    }
    final payload = jsonDecode(response.body);
    if (payload is! Map || payload['success'] != true) {
      throw const FormatException('Invalid read response.');
    }
  }

  Future<List<MessageComment>> getMessageComments(String id) async {
    final uri = _uri('/api/messages/${Uri.encodeComponent(id)}/comments');
    final response = await _interactionClient
        .get(uri, headers: await AuthHeaders.requiredBearer())
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw Exception('Unable to load comments.');
    }
    final payload = jsonDecode(response.body);
    if (payload is! List) return const [];
    return payload
        .whereType<Map>()
        .map((item) => MessageComment.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<MessageComment> postMessageComment(
    String id, {
    required String text,
  }) async {
    final uri = _uri('/api/messages/${Uri.encodeComponent(id)}/comments');
    final response = await _interactionClient
        .post(
          uri,
          headers: await AuthHeaders.requiredJson(),
          body: jsonEncode({'text': text}),
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 201) {
      throw Exception('Unable to post comment.');
    }
    final payload = jsonDecode(response.body);
    if (payload is Map) {
      return MessageComment.fromJson(Map<String, dynamic>.from(payload));
    }
    throw const FormatException('Invalid comment response.');
  }
}
