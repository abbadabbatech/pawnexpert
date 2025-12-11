import 'dart:convert';
import 'package:http/http.dart' as http;
import 'session_manager.dart';

class CustomerApi {
  final String baseUrl;

  CustomerApi({required this.baseUrl});

  Future<Map<String, String>> _headers() async {
    final token = await SessionManager.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<List<dynamic>> searchCustomers(String query, String shopId) async {
    final headers = await _headers();
    final response = await http.get(
      Uri.parse('$baseUrl/customers?shopId=$shopId&query=$query'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to search customers: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> createCustomer(Map<String, dynamic> data) async {
    final headers = await _headers();
    final response = await http.post(
      Uri.parse('$baseUrl/customers'),
      headers: headers,
      body: jsonEncode(data),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to create customer: ${response.body}');
    }
  }
}
