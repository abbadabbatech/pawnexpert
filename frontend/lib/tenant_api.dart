import 'dart:convert';
import 'api_client.dart';

class TenantApi {
  final ApiClient _client;

  TenantApi({required String baseUrl}) : _client = ApiClient(baseUrl: baseUrl);

  Future<void> createTenant(Map<String, dynamic> tenantData) async {
    final response = await _client.post(
      '/tenants',
      body: tenantData,
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to create tenant: ${response.body}');
    }
  }

  Future<List<dynamic>> getTenants() async {
    final response = await _client.get('/tenants');
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    } else {
      throw Exception('Failed to fetch tenants: ${response.body}');
    }
  }
}
