import 'dart:convert';
import 'api_client.dart';

class UserApi {
  final ApiClient _client;

  UserApi({required String baseUrl}) : _client = ApiClient(baseUrl: baseUrl);

  Future<List<dynamic>> getUsers({String? shopId}) async {
    final response = await _client.get(
      '/users',
      headers: shopId != null ? {'X-Tenant-ID': shopId} : null,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    } else {
      throw Exception('Failed to fetch users: ${response.statusCode}');
    }
  }

  Future<Map<String, dynamic>> createUser(Map<String, dynamic> userData, {String? shopId}) async {
    final response = await _client.post(
      '/users',
      body: userData,
      headers: shopId != null ? {'X-Tenant-ID': shopId} : null,
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to create user: ${response.body}');
    }
  }
}
