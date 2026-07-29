// lib/config/api_config.dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConfig {
  // Base URL from .env file
  static String get baseUrl {
    String url = dotenv.env['BASE_URL'] ?? 'http://localhost:5000/api';
    // Remove trailing slash if exists
    if (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    return url;
  }

  // Auth endpoints
  static String get authBase => '$baseUrl/auth';
  static String get register => '$authBase/register';
  static String get login => '$authBase/login';
  static String get profile => '$authBase/profile';
  static String get updateProfile => '$authBase/profile';

  // Job endpoints (add as you build more features)
  static String get jobs => '$baseUrl/jobs';
  static String get jobDetails => '$baseUrl/jobs';
  static String get applications => '$baseUrl/applications';

  // Company endpoints
  static String get companies => '$baseUrl/companies';
  static String get companyDetails => '$baseUrl/companies';
}
