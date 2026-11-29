import 'package:flutter_test/flutter_test.dart';
import 'package:vpn/services/vpn_service.dart';

void main() {
  group('ApiException', () {
    test('stores message and status code', () {
      final error = ApiException('Invalid credentials', 401);

      expect(error.message, 'Invalid credentials');
      expect(error.status, 401);
      expect(error.toString(), 'Invalid credentials');
    });

    test('unauthorized is true only for HTTP 401', () {
      expect(ApiException('Not logged in', 401).unauthorized, isTrue);
      expect(ApiException('Forbidden', 403).unauthorized, isFalse);
      expect(ApiException('Server error', 500).unauthorized, isFalse);
    });
  });
}
