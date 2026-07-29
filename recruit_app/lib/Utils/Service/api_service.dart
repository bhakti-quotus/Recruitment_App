// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:recruit_app/SignIn-Up/controller/authController.dart';
import 'package:recruit_app/Utils/Config/api_config.dart';

class ApiService {
  // Get base URL from config
  static String get _baseUrl => ApiConfig.baseUrl;

  // Generic GET request
  static Future<http.Response> get(
    String endpoint, {
    bool requiresAuth = true,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl$endpoint');
      final headers = await _getHeaders(requiresAuth);

      print('📤 GET: $url');
      final response = await http.get(url, headers: headers);
      print('📥 Response: ${response.statusCode}');

      return response;
    } catch (e) {
      print('❌ GET Error: $e');
      rethrow;
    }
  }

  // Generic POST request
  static Future<http.Response> post(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl$endpoint');
      final headers = await _getHeaders(requiresAuth);

      print('📤 POST: $url');
      print('📦 Body: $body');
      final response = await http.post(
        url,
        headers: headers,
        body: body != null ? json.encode(body) : null,
      );
      print('📥 Response: ${response.statusCode}');

      return response;
    } catch (e) {
      print('❌ POST Error: $e');
      rethrow;
    }
  }

  // Generic PUT request
  static Future<http.Response> put(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl$endpoint');
      final headers = await _getHeaders(requiresAuth);

      print('📤 PUT: $url');
      print('📦 Body: $body');
      final response = await http.put(
        url,
        headers: headers,
        body: body != null ? json.encode(body) : null,
      );
      print('📥 Response: ${response.statusCode}');

      return response;
    } catch (e) {
      print('❌ PUT Error: $e');
      rethrow;
    }
  }

  // Generic DELETE request
  static Future<http.Response> delete(
    String endpoint, {
    bool requiresAuth = true,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl$endpoint');
      final headers = await _getHeaders(requiresAuth);

      print('📤 DELETE: $url');
      final response = await http.delete(url, headers: headers);
      print('📥 Response: ${response.statusCode}');

      return response;
    } catch (e) {
      print('❌ DELETE Error: $e');
      rethrow;
    }
  }

  // Get headers with optional authorization
  static Future<Map<String, String>> _getHeaders(bool requiresAuth) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (requiresAuth) {
      final token = AuthController.getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }
}
