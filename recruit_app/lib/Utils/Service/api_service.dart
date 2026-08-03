// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/http.dart';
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

  // Generic PATCH request
  static Future<http.Response> patch(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl$endpoint');
      final headers = await _getHeaders(requiresAuth);

      print('📤 PATCH: $url');
      print('📦 Body: $body');
      final response = await http.patch(
        url,
        headers: headers,
        body: body != null ? json.encode(body) : null,
      );
      print('📥 Response: ${response.statusCode}');

      return response;
    } catch (e) {
      print('❌ PATCH Error: $e');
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

  // NEW: Multipart/form-data POST request for file uploads
  static Future<http.StreamedResponse> postMultipart(
    String endpoint, {
    required Map<String, String> fields,
    required List<MultipartFile> files,
    bool requiresAuth = true,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl$endpoint');
      final request = http.MultipartRequest('POST', url);

      // Add headers
      final headers = await _getHeaders(requiresAuth);
      request.headers.addAll(headers);

      // Add fields
      request.fields.addAll(fields);

      // Add files
      for (final file in files) {
        request.files.add(file);
      }

      print('📤 Multipart POST: $url');
      print('📦 Fields: ${request.fields}');
      print('📎 Files: ${files.length}');

      final response = await request.send();
      print('📥 Response: ${response.statusCode}');

      return response;
    } catch (e) {
      print('❌ Multipart POST Error: $e');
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
