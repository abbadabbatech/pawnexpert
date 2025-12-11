import 'dart:convert';
import 'api_client.dart';

class AuthApi {
  final ApiClient _client;

  AuthApi({required String baseUrl}) : _client = ApiClient(baseUrl: baseUrl);

  Future<Map<String, dynamic>> login(String username, String password, {String? shopCode}) async {
    final body = {
      'username': username,
      'password': password,
    };
    if (shopCode != null && shopCode.isNotEmpty) {
      body['shopCode'] = shopCode;
    }

    // We don't set X-Tenant-ID header for Login itself because we pass it in Body (unless system admin)
    // But TenantMiddleware doesn't block if header is missing, so default is fine.
    // However, if we wanted to enforce schema selection via Header even for login, we could.
    // Our AuthService reads body.shopCode. So header is optional here.
    
    final response = await _client.post('/auth/login', body: body);

    if (response.statusCode == 201 || response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Login failed: ${response.statusCode} ${response.body}');
    }
  }
}
