import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/main_page_info.dart';
import 'auth_headers.dart';
import '../config/api_config.dart';
import 'api_http_client.dart';

class MainPageInfoRepository {
  MainPageInfoRepository({String? baseUrl, http.Client? client})
    : _baseUrl = baseUrl ?? _resolveBaseUrl(),
      _client = client ?? ApiHttpClient.shared;

  final String _baseUrl;
  final http.Client _client;
  static const _productionBaseUrl = ApiConfig.productionBaseUrl;

  static String _resolveBaseUrl() {
    if (kReleaseMode) {
      return ApiConfig.releaseBaseUrl;
    }
    const override = String.fromEnvironment('API_BASE_URL', defaultValue: '');
    if (override.isNotEmpty) {
      return override;
    }

    // Prefer the production host for web builds by default so deployed web/admin UI
    // points to the production backend. Developers can still override with
    // `--dart-define=API_BASE_URL=...` for local testing.
    if (kIsWeb) {
      return _productionBaseUrl;
    }

    if (kReleaseMode) {
      return _productionBaseUrl;
    }

    if (Platform.isAndroid) {
      return 'http://10.0.2.2:3001';
    }

    return 'http://localhost:3001';
  }

  String _normalizeUrl(String url) {
    var normalized = url.trim();
    if (normalized.isEmpty) return normalized;

    if (normalized.startsWith('/')) {
      normalized = Uri.parse(_baseUrl).resolve(normalized).toString();
    }

    var uri = Uri.tryParse(normalized);
    if (uri == null) return normalized;

    final baseUri = Uri.tryParse(_baseUrl);
    if (baseUri != null &&
        (uri.host == 'localhost' || uri.host == '10.0.2.2')) {
      uri = uri.replace(
        scheme: baseUri.scheme,
        host: baseUri.host,
        port: baseUri.hasPort ? baseUri.port : null,
      );
    } else if (baseUri != null &&
        baseUri.scheme == 'https' &&
        uri.scheme == 'http') {
      uri = uri.replace(scheme: 'https');
    }

    return uri.toString();
  }

  dynamic _normalizePayload(dynamic value) {
    if (value is String) {
      return _normalizeUrl(value);
    }

    if (value is Map<String, dynamic>) {
      return value.map(
        (key, nested) => MapEntry(key, _normalizePayload(nested)),
      );
    }

    if (value is List) {
      return value.map(_normalizePayload).toList();
    }

    return value;
  }

  static final Map<String, Future<MainPageInfo>> _inFlightMainPageInfo = {};

  Uri _uri(String path) => Uri.parse('$_baseUrl$path');

  Future<String> uploadPoster({
    required String fileName,
    required List<int> bytes,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      _uri('/api/upload/school-poster'),
    );
    request.headers.addAll(await AuthHeaders.bearer());
    request.files.add(
      http.MultipartFile.fromBytes('file', bytes, filename: fileName),
    );

    final response = await _client
        .send(request)
        .timeout(const Duration(seconds: 30));
    final body = await response.stream.bytesToString();

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Unable to upload school poster.');
    }

    try {
      final payload = jsonDecode(body);
      if (payload is Map<String, dynamic> && payload['url'] is String) {
        return _normalizeUrl(payload['url'] as String);
      }
    } catch (_) {
      // fall through to format error below
    }

    throw const FormatException('Invalid poster upload response');
  }

  Future<MainPageInfo> getMainPageInfo() async {
    final headers = await AuthHeaders.bearer();
    final key =
        '${_uri('/api/mainpage-info')}|${headers['Authorization'] ?? ''}';
    final existing = _inFlightMainPageInfo[key];
    if (existing != null) return existing;

    late final Future<MainPageInfo> request;
    request = _fetchMainPageInfo(headers: headers).whenComplete(() {
      if (identical(_inFlightMainPageInfo[key], request)) {
        _inFlightMainPageInfo.remove(key);
      }
    });
    _inFlightMainPageInfo[key] = request;
    return request;
  }

  Future<MainPageInfo> getAdminMainPageInfo() {
    return _fetchMainPageInfo(requireAuthentication: true);
  }

  Future<MainPageInfo> getSplashScreen() async {
    const path = '/api/mainpage-info/splash';
    final uri = _uri(path);
    final headers = await _splashHeaders('GET', uri);
    final response = await ApiHttpClient.get(
      uri,
      client: _client,
      headers: headers,
    );
    if (response.statusCode != 200) {
      debugPrint('GET $path failed with HTTP ${response.statusCode}.');
      throw Exception('Unable to load splash screen (${response.statusCode}).');
    }

    final payload = jsonDecode(response.body);
    if (payload is! Map<String, dynamic>) {
      throw const FormatException('Invalid splash screen payload');
    }
    return MainPageInfo.fromJson(
      Map<String, dynamic>.from(
        _normalizePayload(payload) as Map<String, dynamic>,
      ),
    );
  }

  Future<MainPageInfo> _fetchMainPageInfo({
    Map<String, String>? headers,
    bool requireAuthentication = false,
  }) async {
    final requestHeaders =
        headers ??
        (requireAuthentication
            ? await AuthHeaders.requiredBearer()
            : await AuthHeaders.bearer());
    final response = await ApiHttpClient.get(
      _uri('/api/mainpage-info'),
      client: _client,
      headers: requestHeaders,
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to load MongoDB school configuration');
    }

    final payload = jsonDecode(response.body);
    if (payload is! Map<String, dynamic>) {
      throw const FormatException('Invalid main page payload');
    }
    final normalizedPayload = Map<String, dynamic>.from(
      _normalizePayload(payload) as Map<String, dynamic>,
    );

    // Backwards compatibility: Some older writes incorrectly stored homeContent
    // inside schoolContent.homeContent. If top-level homeContent is missing but
    // schoolContent.homeContent exists, promote it to top-level so the app reads
    // the correct Home-only content without affecting schoolContent.members.
    try {
      final List<dynamic>? topHomeContent =
          normalizedPayload['homeContent'] is List
          ? List<dynamic>.from(
              normalizedPayload['homeContent'] as List<dynamic>,
            )
          : null;
      final List<dynamic>? legacyHomeContent =
          normalizedPayload['schoolContent'] is Map<String, dynamic> &&
              (normalizedPayload['schoolContent'] as Map<String, dynamic>)
                  .containsKey('homeContent')
          ? List<dynamic>.from(
              (normalizedPayload['schoolContent']
                      as Map<String, dynamic>)['homeContent']
                  as List<dynamic>,
            )
          : null;

      if (legacyHomeContent != null && legacyHomeContent.isNotEmpty) {
        if (topHomeContent == null ||
            topHomeContent.length < legacyHomeContent.length) {
          normalizedPayload['homeContent'] = legacyHomeContent;
        }
      }
    } catch (_) {
      // ignore and continue
    }

    debugPrint(
      'Loaded school poster URL: ${normalizedPayload['schoolSettings']?['schoolPoster'] ?? 'empty'}',
    );
    try {
      final loadedQuote = normalizedPayload['splashScreen']?['quote'] ?? '';
      debugPrint('Loaded splash quote: $loadedQuote');
    } catch (_) {}
    return MainPageInfo.fromJson(normalizedPayload);
  }

  Future<MainPageInfo> updateMainPageInfo(MainPageInfo info) async {
    final response = await _client
        .put(
          _uri('/api/mainpage-info'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(info.toJson()),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200 && response.statusCode != 201) {
      debugPrint(
        '_updateSection failed: ${response.statusCode} ${response.body}',
      );
      throw Exception(
        'Unable to save changes (${response.statusCode}): ${response.body}',
      );
    }

    final payload = jsonDecode(response.body);
    if (payload is! Map<String, dynamic>) {
      throw const FormatException('Invalid updated main page payload');
    }
    return MainPageInfo.fromJson(
      Map<String, dynamic>.from(
        _normalizePayload(payload) as Map<String, dynamic>,
      ),
    );
  }

  Future<MainPageInfo> updateSplashScreen(Map<String, dynamic> payload) async {
    return _updateSection(
      '/api/mainpage-info/splash',
      payload,
      splashAuthentication: true,
    );
  }

  Future<MainPageInfo> updateSchoolSettings(
    Map<String, dynamic> payload,
  ) async {
    return _updateSection('/api/mainpage-info/settings', payload);
  }

  Future<MainPageInfo> updateSchoolContent(Map<String, dynamic> payload) async {
    return _updateSection('/api/mainpage-info/content', payload);
  }

  Future<MainPageInfo> updateGradePage(Map<String, dynamic> payload) async {
    return _updateSection(
      '/api/mainpage-info/grades',
      payload,
      requireAuthentication: true,
    );
  }

  Future<MainPageInfo> _updateSection(
    String path,
    Map<String, dynamic> payload, {
    bool splashAuthentication = false,
    bool requireAuthentication = false,
  }) async {
    final uri = _uri(path);
    final headers = splashAuthentication
        ? await _splashHeaders('PUT', uri, includeJsonContentType: true)
        : requireAuthentication
        ? await AuthHeaders.requiredJson()
        : await AuthHeaders.json();
    final response = await _client
        .put(uri, headers: headers, body: jsonEncode(payload))
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200 && response.statusCode != 201) {
      debugPrint('PUT $path failed with HTTP ${response.statusCode}.');
      throw Exception('Unable to save changes (${response.statusCode}).');
    }

    debugPrint(
      '_updateSection response: ${response.statusCode} -- body length: ${response.body.length}',
    );
    dynamic parsed;
    try {
      parsed = jsonDecode(response.body);
      debugPrint('_updateSection parsed successfully: ${parsed.runtimeType}');
    } catch (e) {
      debugPrint(
        '_updateSection jsonDecode failed: $e -- body: ${response.body}',
      );
      throw FormatException(
        'Invalid JSON response from server: ${e.toString()}',
      );
    }
    if (parsed is! Map<String, dynamic>) {
      debugPrint(
        '_updateSection unexpected payload type: ${parsed.runtimeType} -- body: ${response.body}',
      );
      throw const FormatException('Invalid section payload');
    }

    final normalized = Map<String, dynamic>.from(
      _normalizePayload(parsed) as Map<String, dynamic>,
    );

    // Backwards compatibility: promote nested schoolContent.homeContent -> top-level homeContent
    try {
      final List<dynamic>? topHomeContent = normalized['homeContent'] is List
          ? List<dynamic>.from(normalized['homeContent'] as List<dynamic>)
          : null;
      final List<dynamic>? legacyHomeContent =
          normalized['schoolContent'] is Map<String, dynamic> &&
              (normalized['schoolContent'] as Map<String, dynamic>).containsKey(
                'homeContent',
              )
          ? List<dynamic>.from(
              (normalized['schoolContent']
                      as Map<String, dynamic>)['homeContent']
                  as List<dynamic>,
            )
          : null;

      if (legacyHomeContent != null && legacyHomeContent.isNotEmpty) {
        if (topHomeContent == null ||
            topHomeContent.length < legacyHomeContent.length) {
          normalized['homeContent'] = legacyHomeContent;
        }
      }
    } catch (_) {}

    return MainPageInfo.fromJson(normalized);
  }

  Future<Map<String, String>> _splashHeaders(
    String method,
    Uri uri, {
    bool includeJsonContentType = false,
  }) async {
    final headers = includeJsonContentType
        ? await AuthHeaders.json()
        : await AuthHeaders.bearer();
    final authorization = headers['Authorization'];
    final tokenExists =
        authorization != null &&
        authorization.startsWith('Bearer ') &&
        authorization.substring('Bearer '.length).trim().isNotEmpty;
    final authorizationHeaderAttached =
        authorization != null && authorization.isNotEmpty;
    debugPrint(
      'HTTP $method $uri tokenExists=$tokenExists '
      'authorizationHeaderAttached=$authorizationHeaderAttached',
    );
    if (!tokenExists || !authorizationHeaderAttached) {
      throw StateError(
        'Backend authentication token is unavailable. Please sign in again.',
      );
    }
    return headers;
  }
}
