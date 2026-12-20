import 'dart:async';

import 'package:http/http.dart' as http;

class ApiHttpClient {
  ApiHttpClient._();

  static final http.Client shared = http.Client();
  static const requestTimeout = Duration(seconds: 15);
  static const configurationRequestTimeout = Duration(seconds: 75);
  static const _maxRetries = 2;

  static Future<http.Response> get(
    Uri uri, {
    http.Client? client,
    Map<String, String>? headers,
    Duration timeout = requestTimeout,
    int maxRetries = _maxRetries,
  }) async {
    final requestClient = client ?? shared;

    for (var attempt = 0; ; attempt++) {
      final response = await requestClient
          .get(uri, headers: headers)
          .timeout(timeout);
      if (!_isRetryableStatus(response.statusCode) || attempt >= maxRetries) {
        return response;
      }

      await Future<void>.delayed(Duration(milliseconds: 200 * (1 << attempt)));
    }
  }

  static bool _isRetryableStatus(int statusCode) =>
      statusCode == 408 ||
      statusCode == 429 ||
      statusCode == 500 ||
      statusCode == 502 ||
      statusCode == 503 ||
      statusCode == 504;
}
