import 'dart:convert';

import 'package:http/http.dart' as http;

class ServerService {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue:
        'https://br-square-scene-befneeow-servers.compute.c-9.us-east-2.aws.neon.tech',
  );

  static Future<List<Map<String, String>>> fetchServers({
    http.Client? client,
  }) async {
    final httpClient = client ?? http.Client();
    final bool shouldClose = client == null;

    try {
      final uri = Uri.parse('$baseUrl/servers');
      final response = await httpClient
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw Exception('Server returned HTTP ${response.statusCode}');
      }

      final Map<String, dynamic> decoded =
          jsonDecode(response.body) as Map<String, dynamic>;
      final List<dynamic> rawServers = decoded['servers'] as List<dynamic>;

      return rawServers.map((item) {
        final map = item as Map<String, dynamic>;
        return <String, String>{
          'country': (map['country'] ?? '').toString(),
          'city': (map['city'] ?? '').toString(),
          'ping': (map['ping'] ?? '0').toString(),
          'flag': (map['flag'] ?? '').toString(),
          'endpoint': (map['endpoint'] ?? '').toString(),
          'apiUrl': (map['apiUrl'] ?? '').toString(),
        };
      }).toList();
    } finally {
      if (shouldClose) {
        httpClient.close();
      }
    }
  }
}
