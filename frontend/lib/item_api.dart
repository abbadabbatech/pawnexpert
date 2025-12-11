import 'dart:convert';
import 'package:http/http.dart' as http;
import 'session_manager.dart';

class ItemApi {
  final String baseUrl;

  ItemApi({required this.baseUrl});

  Future<Map<String, String>> _headers() async {
    final token = await SessionManager.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>> createItem(Map<String, dynamic> data) async {
    final headers = await _headers();
    final response = await http.post(
      Uri.parse('$baseUrl/items'),
      headers: headers,
      body: jsonEncode(data),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to create item: ${response.body}');
    }
  }

  Future<List<dynamic>> getItems(String shopId, {String query = ''}) async {
    final headers = await _headers();
    final response = await http.get(
      Uri.parse('$baseUrl/items?shopId=$shopId&query=$query'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load items: ${response.body}');
    }
  }
}
