import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vpn/services/server_service.dart';

void main() {
  group('ServerService.fetchServers', () {
    test('parses valid server list and converts ping to string', () async {
      late http.Request capturedRequest;
      final client = MockClient((request) async {
        capturedRequest = request;
        return http.Response(
          jsonEncode({
            'servers': [
              {
                'id': 1,
                'country': 'Canada',
                'city': 'Toronto (vpn1)',
                'flag': '🇨🇦',
                'ping': 24,
                'endpoint': '20.104.103.148:51820',
                'apiUrl': 'http://20.104.103.148:3000',
              },
              {
                'id': 2,
                'country': 'Canada',
                'city': 'Toronto (vpn2)',
                'flag': '🇨🇦',
                'ping': '24',
                'endpoint': '20.220.221.105:51820',
                'apiUrl': 'http://20.220.221.105:3000',
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final servers = await ServerService.fetchServers(client: client);

      expect(capturedRequest.url.path, '/servers');
      expect(capturedRequest.headers['Accept'], 'application/json');
      expect(servers, hasLength(2));
      expect(servers[0], {
        'country': 'Canada',
        'city': 'Toronto (vpn1)',
        'ping': '24',
        'flag': '🇨🇦',
        'endpoint': '20.104.103.148:51820',
        'apiUrl': 'http://20.104.103.148:3000',
      });
      expect(servers[1], {
        'country': 'Canada',
        'city': 'Toronto (vpn2)',
        'ping': '24',
        'flag': '🇨🇦',
        'endpoint': '20.220.221.105:51820',
        'apiUrl': 'http://20.220.221.105:3000',
      });
    });

    test('uses default values when optional fields are null', () async {
      final client = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'servers': [
              {'country': null, 'city': null, 'flag': null, 'ping': null},
            ],
          }),
          200,
        );
      });

      final servers = await ServerService.fetchServers(client: client);

      expect(servers, [
        {
          'country': '',
          'city': '',
          'ping': '0',
          'flag': '',
          'endpoint': '',
          'apiUrl': '',
        },
      ]);
    });

    test('returns empty list when servers array is empty', () async {
      final client = MockClient((_) async {
        return http.Response(jsonEncode({'servers': []}), 200);
      });

      final servers = await ServerService.fetchServers(client: client);

      expect(servers, isEmpty);
    });

    test('throws Exception on non-200 HTTP response', () async {
      final client = MockClient((_) async {
        return http.Response('Internal Server Error', 500);
      });

      await expectLater(
        () => ServerService.fetchServers(client: client),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('HTTP 500'),
          ),
        ),
      );
    });

    test('throws FormatException on invalid JSON body', () async {
      final client = MockClient((_) async {
        return http.Response('not-json', 200);
      });

      await expectLater(
        () => ServerService.fetchServers(client: client),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
