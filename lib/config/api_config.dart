import 'package:flutter/foundation.dart';

class ApiConfig {
  ApiConfig._();

  static const _configuredBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
  );

  static String get baseUrl {
    if (_configuredBaseUrl.isNotEmpty) return _configuredBaseUrl;
    return kIsWeb
        ? 'https://school-app-1uep.onrender.com'
        : 'https://school-backend-staging.onrender.com';
  }

  static String normalizeResourceUrl(String url) {
    final normalized = url.trim();
    if (normalized.isEmpty) return normalized;

    if (RegExp(r'^/9j/[A-Za-z0-9+/=\r\n]+$').hasMatch(normalized)) {
      return normalized;
    }

    final uri = Uri.tryParse(normalized);
    if (uri == null) return normalized;

    final baseUri = Uri.parse(baseUrl);
    if (uri.hasScheme &&
        uri.host.isNotEmpty &&
        (uri.path.startsWith('/api/') || uri.path.startsWith('/uploads/'))) {
      return baseUri
          .replace(
            path: uri.path,
            query: uri.hasQuery ? uri.query : null,
            fragment: uri.hasFragment ? uri.fragment : null,
          )
          .toString();
    }

    if (normalized.startsWith('/')) {
      return baseUri.resolve(normalized).toString();
    }

    if (uri.scheme == 'http') {
      return uri.replace(scheme: 'https').toString();
    }

    return normalized;
  }
}
