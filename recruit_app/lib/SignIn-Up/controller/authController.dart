// lib/SignIn-Up/controller/auth_controller.dart
import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:recruit_app/SignIn-Up/model/auth_data.dart';
import 'package:recruit_app/SignIn-Up/model/auth_response.dart';
import 'package:recruit_app/SignIn-Up/model/user_model.dart';
import 'package:recruit_app/Utils/Service/api_service.dart';

class AuthController {
  // Hive box names
  static const String _authBoxName = 'authBox';
  static const String _userBoxName = 'userBox';

  // Keys
  static const String _tokenKey = 'token';
  static const String _userKey = 'user';

  // Get boxes with type checking
  static Box<dynamic> get _authBox {
    try {
      return Hive.box(_authBoxName);
    } catch (e) {
      throw Exception('Auth box is not open');
    }
  }

  static Box<User> get _userBox {
    try {
      return Hive.box<User>(_userBoxName);
    } catch (e) {
      throw Exception('User box is not open');
    }
  }

  // Register user
  static Future<AuthResponse> register({
    required String email,
    required String password,
    required String name,
    String role = 'user',
  }) async {
    try {
      final response = await ApiService.post(
        '/auth/register', // Using ApiService
        body: {
          'email': email,
          'password': password,
          'name': name,
          'role': role,
        },
        requiresAuth: false, // No token needed for registration
      );

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 201) {
        final authData = AuthData.fromJson(responseData['data']);
        await _saveAuthData(authData);

        return AuthResponse(
          success: true,
          message: responseData['message'] ?? 'Registration successful',
          data: authData,
        );
      } else {
        return AuthResponse(
          success: false,
          message: 'Registration failed',
          error: responseData['error'] ?? 'Unknown error occurred',
        );
      }
    } catch (e) {
      return AuthResponse(
        success: false,
        message: 'Network error',
        error: e.toString(),
      );
    }
  }

  // Login user
  static Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await ApiService.post(
        '/auth/login', // Using ApiService
        body: {'email': email, 'password': password},
        requiresAuth: false, // No token needed for login
      );

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        final authData = AuthData.fromJson(responseData['data']);
        await _saveAuthData(authData);

        return AuthResponse(
          success: true,
          message: responseData['message'] ?? 'Login successful',
          data: authData,
        );
      } else {
        return AuthResponse(
          success: false,
          message: 'Login failed',
          error: responseData['error'] ?? 'Invalid email or password',
        );
      }
    } catch (e) {
      return AuthResponse(
        success: false,
        message: 'Network error',
        error: e.toString(),
      );
    }
  }

  // Get current user profile
  static Future<AuthResponse> getProfile() async {
    try {
      final token = await _getToken();
      if (token == null) {
        return AuthResponse(
          success: false,
          message: 'Not authenticated',
          error: 'No token found',
        );
      }

      final response = await ApiService.get(
        '/auth/profile', // Using ApiService - token auto-added
      );

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        final userData = responseData['data']['user'];
        final user = User.fromJson(userData);

        await _userBox.put(_userKey, user);

        return AuthResponse(
          success: true,
          message: 'Profile fetched successfully',
          data: AuthData(user: user, token: token),
        );
      } else {
        if (response.statusCode == 401) {
          await _clearAuthData();
        }

        return AuthResponse(
          success: false,
          message: 'Failed to get profile',
          error: responseData['error'] ?? 'Unknown error occurred',
        );
      }
    } catch (e) {
      return AuthResponse(
        success: false,
        message: 'Network error',
        error: e.toString(),
      );
    }
  }

  // Update user profile
  static Future<AuthResponse> updateProfile({
    required String firstName,
    required String lastName,
    required String location,
    required String city,
    required String title,
    required String company,
    required String industry,
  }) async {
    try {
      final token = await _getToken();
      if (token == null) {
        return AuthResponse(
          success: false,
          message: 'Not authenticated',
          error: 'No token found',
        );
      }

      final response = await ApiService.put(
        '/auth/profile', // Using ApiService - token auto-added
        body: {
          'firstName': firstName,
          'lastName': lastName,
          'location': location,
          'city': city,
          'title': title,
          'company': company,
          'industry': industry,
        },
      );

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        final userData = responseData['data']['user'];
        final user = User.fromJson(userData);

        await _userBox.put(_userKey, user);

        return AuthResponse(
          success: true,
          message: 'Profile updated successfully',
          data: AuthData(user: user, token: token),
        );
      } else {
        return AuthResponse(
          success: false,
          message: 'Failed to update profile',
          error: responseData['error'] ?? 'Unknown error occurred',
        );
      }
    } catch (e) {
      return AuthResponse(
        success: false,
        message: 'Network error',
        error: e.toString(),
      );
    }
  }

  // Logout user
  static Future<void> logout() async {
    await _clearAuthData();
  }

  // Check if user is authenticated
  static Future<bool> isAuthenticated() async {
    try {
      final token = await _getToken();
      return token != null;
    } catch (e) {
      return false;
    }
  }

  // Get stored user data
  static User? getStoredUser() {
    try {
      return _userBox.get(_userKey);
    } catch (e) {
      return null;
    }
  }

  // Get stored token
  static String? getToken() {
    try {
      return _authBox.get(_tokenKey) as String?;
    } catch (e) {
      return null;
    }
  }

  // Private methods
  static Future<void> _saveAuthData(AuthData authData) async {
    try {
      await _authBox.put(_tokenKey, authData.token);
      await _userBox.put(_userKey, authData.user);
    } catch (e) {
      print('Error saving auth data: $e');
    }
  }

  static Future<void> _clearAuthData() async {
    try {
      await _authBox.delete(_tokenKey);
      await _userBox.delete(_userKey);
    } catch (e) {
      print('Error clearing auth data: $e');
    }
  }

  static Future<String?> _getToken() async {
    try {
      final token = _authBox.get(_tokenKey);
      return token as String?;
    } catch (e) {
      return null;
    }
  }
}
