import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/support_page_content.dart';
import 'api_http_client.dart';
import 'auth_headers.dart';

class SupportPageRequestException implements Exception {
  const SupportPageRequestException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => '$message (HTTP $statusCode)';
}

class SupportPageService {
  const SupportPageService({this.baseUrl, this.client});

  final String? baseUrl;
  final http.Client? client;

  String get _resolvedBaseUrl => baseUrl ?? ApiConfig.baseUrl;
  http.Client get _resolvedClient => client ?? ApiHttpClient.shared;

  Uri _uri(String path) => Uri.parse('$_resolvedBaseUrl$path');

  Future<List<SupportPageContent>> list() async {
    final response = await ApiHttpClient.get(
      _uri('/api/support-page'),
      client: _resolvedClient,
    );
    if (response.statusCode != 200) {
      throw SupportPageRequestException(
        response.statusCode,
        _message(response.statusCode, response.body),
      );
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw const FormatException('Invalid support page payload');
    }
    return decoded
        .map(
          (item) =>
              SupportPageContent.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();
  }

  Future<SupportPageContent> create(SupportPageContent item) async {
    final response = await _resolvedClient
        .post(
          _uri('/api/support-page'),
          headers: await AuthHeaders.requiredJson(),
          body: jsonEncode(_payload(item)),
        )
        .timeout(ApiHttpClient.requestTimeout);
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw SupportPageRequestException(
        response.statusCode,
        _message(response.statusCode, response.body),
      );
    }
    return SupportPageContent.fromJson(
      Map<String, dynamic>.from(jsonDecode(response.body)),
    );
  }

  Future<SupportPageContent> update(SupportPageContent item) async {
    final response = await _resolvedClient
        .put(
          _uri('/api/support-page/${Uri.encodeComponent(item.id)}'),
          headers: await AuthHeaders.requiredJson(),
          body: jsonEncode(_payload(item)),
        )
        .timeout(ApiHttpClient.requestTimeout);
    if (response.statusCode != 200) {
      throw SupportPageRequestException(
        response.statusCode,
        _message(response.statusCode, response.body),
      );
    }
    return SupportPageContent.fromJson(
      Map<String, dynamic>.from(jsonDecode(response.body)),
    );
  }

  Future<void> delete(String id) async {
    final response = await _resolvedClient
        .delete(
          _uri('/api/support-page/${Uri.encodeComponent(id)}'),
          headers: await AuthHeaders.requiredBearer(),
        )
        .timeout(ApiHttpClient.requestTimeout);
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw SupportPageRequestException(
        response.statusCode,
        _message(response.statusCode, response.body),
      );
    }
  }

  Map<String, dynamic> _payload(SupportPageContent item) => {
    'title': item.title,
    'description': item.description,
    'category': item.category,
    'contactInfo': item.contactInfo,
    'helpInfo': item.helpInfo,
    'iconKey': item.iconKey,
    'categoryIconKey': item.categoryIconKey,
    'order': item.order,
  };

  String _message(int statusCode, String body) {
    try {
      final value = jsonDecode(body);
      if (value is Map && value['message'] != null) {
        return value['message'].toString();
      }
    } catch (_) {}
    return 'Request failed ($statusCode).';
  }
}
