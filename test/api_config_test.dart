import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app/config/api_config.dart';

void main() {
  group('ApiConfig', () {
    test('selects the platform-specific default API', () {
      expect(
        ApiConfig.baseUrl,
        kIsWeb
            ? 'https://school-app-1uep.onrender.com'
            : 'https://school-backend-staging.onrender.com',
      );
      expect(Uri.parse(ApiConfig.baseUrl).scheme, 'https');
      expect(ApiConfig.baseUrl.endsWith('/'), isFalse);
    });

    test('resolves backend resource paths through the approved origin', () {
      expect(
        ApiConfig.normalizeResourceUrl('/api/images/poster'),
        '${ApiConfig.baseUrl}/api/images/poster',
      );
      expect(
        ApiConfig.normalizeResourceUrl('https://cdn.example.com/poster.jpg'),
        'https://cdn.example.com/poster.jpg',
      );
    });

    test('preserves raw Base64 JPEG values that begin with /9j/', () {
      const jpegBase64 = '/9j/AAECAwQFBgcICQ==';

      expect(ApiConfig.normalizeResourceUrl(jpegBase64), jpegBase64);
    });
  });
}
