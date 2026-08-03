// lib/SignIn-Up/controller/auth_controller.dart
import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:recruit_app/SignIn-Up/model/auth_data.dart';
import 'package:recruit_app/SignIn-Up/model/auth_response.dart';
import 'package:recruit_app/SignIn-Up/model/user_model.dart';
import 'package:recruit_app/Utils/Service/api_service.dart';

class AuthController {
  static const String _authBoxName = 'authBox';
  static const String _userBoxName = 'userBox';
  static const String _tokenKey = 'token';
  static const String _userKey = 'user';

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

  // ============================================================
  // AUTHENTICATION METHODS
  // ============================================================

  // Register user with ALL fields
  static Future<AuthResponse> register({
    required String email,
    required String password,
    required String name,
    String role = 'user',
    String? firstName,
    String? lastName,
    String? location,
    String? city,
    String? title,
    String? company,
    String? industry,
    String? nickname,
    String? pronouns,
    String? headline,
    String? githubUrl,
    String? companyTag,
    String? publicProfileUrl,
    String? profileImageUrl,
    int? connections,
    List<Experience>? experience,
    List<Education>? education,
    List<Skill>? skills,
    int? totalEducationCount,
    int? totalSkillCount,
    bool? verified,
  }) async {
    try {
      final body = {
        'email': email,
        'password': password,
        'name': name,
        'role': role,
        if (firstName != null && firstName.isNotEmpty) 'firstName': firstName,
        if (lastName != null && lastName.isNotEmpty) 'lastName': lastName,
        if (location != null && location.isNotEmpty) 'location': location,
        if (city != null && city.isNotEmpty) 'city': city,
        if (title != null && title.isNotEmpty) 'title': title,
        if (company != null && company.isNotEmpty) 'company': company,
        if (industry != null && industry.isNotEmpty) 'industry': industry,
        if (nickname != null && nickname.isNotEmpty) 'nickname': nickname,
        if (pronouns != null && pronouns.isNotEmpty) 'pronouns': pronouns,
        if (headline != null && headline.isNotEmpty) 'headline': headline,
        if (githubUrl != null && githubUrl.isNotEmpty) 'githubUrl': githubUrl,
        if (companyTag != null && companyTag.isNotEmpty)
          'companyTag': companyTag,
        if (publicProfileUrl != null && publicProfileUrl.isNotEmpty)
          'publicProfileUrl': publicProfileUrl,
        if (profileImageUrl != null && profileImageUrl.isNotEmpty)
          'profileImageUrl': profileImageUrl,
        if (connections != null) 'connections': connections,
        if (experience != null && experience.isNotEmpty)
          'experience': experience.map((e) => e.toJson()).toList(),
        if (education != null && education.isNotEmpty)
          'education': education.map((e) => e.toJson()).toList(),
        if (skills != null && skills.isNotEmpty)
          'skills': skills.map((e) => e.toJson()).toList(),
        if (totalEducationCount != null)
          'totalEducationCount': totalEducationCount,
        if (totalSkillCount != null) 'totalSkillCount': totalSkillCount,
        if (verified != null) 'verified': verified,
      };

      final response = await ApiService.post(
        '/auth/register',
        body: body,
        requiresAuth: false,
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
        '/auth/login',
        body: {'email': email, 'password': password},
        requiresAuth: false,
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

      final response = await ApiService.get('/auth/profile');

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

  // ============================================================
  // PROFILE UPDATE METHODS
  // ============================================================

  // Update complete profile
  static Future<AuthResponse> updateCompleteProfile({
    required String firstName,
    required String lastName,
    String? nickname,
    String? pronouns,
    String? headline,
    String? company,
    String? companyTag,
    String? location,
    String? city,
    String? title,
    String? industry,
    String? githubUrl,
    String? publicProfileUrl,
    String? profileImageUrl,
    List<Experience>? experience,
    List<Education>? education,
    List<Skill>? skills,
    int? totalEducationCount,
    int? totalSkillCount,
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

      final body = {
        'firstName': firstName,
        'lastName': lastName,
        if (nickname != null && nickname.isNotEmpty) 'nickname': nickname,
        if (pronouns != null && pronouns.isNotEmpty) 'pronouns': pronouns,
        if (headline != null && headline.isNotEmpty) 'headline': headline,
        if (company != null && company.isNotEmpty) 'company': company,
        if (companyTag != null && companyTag.isNotEmpty)
          'companyTag': companyTag,
        if (location != null && location.isNotEmpty) 'location': location,
        if (city != null && city.isNotEmpty) 'city': city,
        if (title != null && title.isNotEmpty) 'title': title,
        if (industry != null && industry.isNotEmpty) 'industry': industry,
        if (githubUrl != null && githubUrl.isNotEmpty) 'githubUrl': githubUrl,
        if (publicProfileUrl != null && publicProfileUrl.isNotEmpty)
          'publicProfileUrl': publicProfileUrl,
        if (profileImageUrl != null && profileImageUrl.isNotEmpty)
          'profileImageUrl': profileImageUrl,
        if (experience != null && experience.isNotEmpty)
          'experience': experience.map((e) => e.toJson()).toList(),
        if (education != null && education.isNotEmpty)
          'education': education.map((e) => e.toJson()).toList(),
        if (skills != null && skills.isNotEmpty)
          'skills': skills.map((e) => e.toJson()).toList(),
        if (totalEducationCount != null)
          'totalEducationCount': totalEducationCount,
        if (totalSkillCount != null) 'totalSkillCount': totalSkillCount,
      };

      final response = await ApiService.put(
        '/auth/profile/complete',
        body: body,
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

  // Update profile image
  static Future<AuthResponse> updateProfileImage(String imageUrl) async {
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
        '/auth/profile/image',
        body: {'imageUrl': imageUrl},
      );

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        final userData = responseData['data']['user'];
        final user = User.fromJson(userData);
        await _userBox.put(_userKey, user);

        return AuthResponse(
          success: true,
          message: 'Profile image updated successfully',
          data: AuthData(user: user, token: token),
        );
      } else {
        return AuthResponse(
          success: false,
          message: 'Failed to update profile image',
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

  // ============================================================
  // EXPERIENCE METHODS
  // ============================================================

  // Add experience
  static Future<AuthResponse> addExperience(Experience experience) async {
    try {
      final token = await _getToken();
      if (token == null) {
        return AuthResponse(
          success: false,
          message: 'Not authenticated',
          error: 'No token found',
        );
      }

      final response = await ApiService.post(
        '/auth/profile/experience',
        body: experience.toJson(),
      );

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        final userData = responseData['data']['user'];
        final user = User.fromJson(userData);
        await _userBox.put(_userKey, user);

        return AuthResponse(
          success: true,
          message: 'Experience added successfully',
          data: AuthData(user: user, token: token),
        );
      } else {
        return AuthResponse(
          success: false,
          message: 'Failed to add experience',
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

  // ============================================================
  // EDUCATION METHODS
  // ============================================================

  // Add education
  static Future<AuthResponse> addEducation(Education education) async {
    try {
      final token = await _getToken();
      if (token == null) {
        return AuthResponse(
          success: false,
          message: 'Not authenticated',
          error: 'No token found',
        );
      }

      final response = await ApiService.post(
        '/auth/profile/education',
        body: education.toJson(),
      );

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        final userData = responseData['data']['user'];
        final user = User.fromJson(userData);
        await _userBox.put(_userKey, user);

        return AuthResponse(
          success: true,
          message: 'Education added successfully',
          data: AuthData(user: user, token: token),
        );
      } else {
        return AuthResponse(
          success: false,
          message: 'Failed to add education',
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

  // ============================================================
  // SKILLS METHODS
  // ============================================================

  // Add skill
  static Future<AuthResponse> addSkill(Skill skill) async {
    try {
      final token = await _getToken();
      if (token == null) {
        return AuthResponse(
          success: false,
          message: 'Not authenticated',
          error: 'No token found',
        );
      }

      final response = await ApiService.post(
        '/auth/profile/skill',
        body: skill.toJson(),
      );

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        final userData = responseData['data']['user'];
        final user = User.fromJson(userData);
        await _userBox.put(_userKey, user);

        return AuthResponse(
          success: true,
          message: 'Skill added successfully',
          data: AuthData(user: user, token: token),
        );
      } else {
        return AuthResponse(
          success: false,
          message: 'Failed to add skill',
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

  // ============================================================
  // HELPER METHODS
  // ============================================================

  // Logout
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

  // ============================================================
  // PRIVATE METHODS
  // ============================================================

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

  static Future<void> updateStoredUser(User user) async {
    try {
      await _userBox.put(_userKey, user);
    } catch (e) {
      print('Error updating stored user: $e');
    }
  }
}
