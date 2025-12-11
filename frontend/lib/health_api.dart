import 'dart:convert';
import 'api_client.dart';

class HealthApi {
  final ApiClient _client;

  HealthApi({required String baseUrl}) : _client = ApiClient(baseUrl: baseUrl);

  /// Calls the `/health` endpoint of the NestJS backend.
  /// Returns a map with `status` and `timestamp` on success.
  Future<Map<String, dynamic>> checkHealth() async {
    try {
      final response = await _client.get('/health');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to check health: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to connect to backend: $e');
    }
  }
}
