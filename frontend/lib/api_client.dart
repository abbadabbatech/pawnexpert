import 'dart:convert';
import 'package:http/http.dart' as http;
import 'session_manager.dart';

class ApiClient {
  final String baseUrl;

  ApiClient({required this.baseUrl});

  Future<Map<String, String>> _getHeaders() async {
    final headers = {'Content-Type': 'application/json'};
    final shopCode = await SessionManager.getShopCode();
    if (shopCode != null && shopCode.isNotEmpty) {
      headers['X-Tenant-ID'] = shopCode;
    }
    return headers;
  }

  Future<http.Response> get(String endpoint, {Map<String, String>? headers}) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    final reqHeaders = await _getHeaders();
    if (headers != null) {
      reqHeaders.addAll(headers);
    }
    return await http.get(uri, headers: reqHeaders);
  }

  Future<http.Response> post(String endpoint, {Object? body, Map<String, String>? headers}) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    final reqHeaders = await _getHeaders();
    if (headers != null) {
      reqHeaders.addAll(headers);
    }
    return await http.post(uri, headers: reqHeaders, body: jsonEncode(body));
  }
}
