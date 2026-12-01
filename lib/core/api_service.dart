import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

typedef JsonMap = Map<String, dynamic>;
typedef HeaderMap = Map<String, String>;

class ApiService {
  static const String baseUrl = 'http://localhost:5000/api';

  static Future<HeaderMap> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('admin_token') ?? '';
    return {
      'Content-Type': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  static Future<JsonMap> get(String endpoint) async {
    final res = await http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: await _getHeaders(),
    );
    return _handleResponse(res);
  }

  static Future<JsonMap> post(String endpoint, JsonMap body) async {
    final res = await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: await _getHeaders(),
      body: jsonEncode(body),
    );
    return _handleResponse(res);
  }

  static Future<JsonMap> put(String endpoint, JsonMap body) async {
    final res = await http.put(
      Uri.parse('$baseUrl$endpoint'),
      headers: await _getHeaders(),
      body: jsonEncode(body),
    );
    return _handleResponse(res);
  }

  static Future<JsonMap> patch(String endpoint, JsonMap body) async {
    final res = await http.patch(
      Uri.parse('$baseUrl$endpoint'),
      headers: await _getHeaders(),
      body: jsonEncode(body),
    );
    return _handleResponse(res);
  }

  static Future<JsonMap> delete(String endpoint) async {
    final res = await http.delete(
      Uri.parse('$baseUrl$endpoint'),
      headers: await _getHeaders(),
    );
    return _handleResponse(res);
  }

  static JsonMap _handleResponse(http.Response res) {
    final data = jsonDecode(utf8.decode(res.bodyBytes));
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return data is JsonMap ? data : {'success': true, 'data': data};
    }
    throw Exception(
      data['message'] ?? 'Lỗi kết nối máy chủ (${res.statusCode})',
    );
  }
}
