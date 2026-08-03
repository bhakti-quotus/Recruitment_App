// lib/Job/controller/application_controller.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:recruit_app/Job/model/job_application_model.dart';
import 'package:recruit_app/Utils/Service/api_service.dart';
import 'package:recruit_app/SignIn-Up/controller/authController.dart';

class ApplicationController {
  /// Submit a job application with resume file
  static Future<ApplicationResponse> submitApplication({
    required String jobId,
    required String name,
    required String email,
    required String phone,
    required String location,
    required String coverLetter,
    required List<Map<String, dynamic>> screeningAnswers,
    required File? resumeFile,
    String? resumeFileName,
  }) async {
    try {
      // Check authentication
      final token = AuthController.getToken();
      if (token == null) {
        return ApplicationResponse(
          success: false,
          message: 'Authentication required',
          error: 'No token found',
        );
      }

      // Build fields
      final fields = {
        'jobId': jobId,
        'name': name,
        'email': email,
        'phone': phone,
        'location': location,
        'coverLetter': coverLetter,
        'screeningAnswers': jsonEncode(screeningAnswers),
      };

      // Build files list
      final files = <http.MultipartFile>[];
      if (resumeFile != null && await resumeFile.exists()) {
        final multipartFile = await http.MultipartFile.fromPath(
          'resume',
          resumeFile.path,
          filename: resumeFileName ?? 'resume.pdf',
        );
        files.add(multipartFile);
      }

      // Send multipart request
      final streamedResponse = await ApiService.postMultipart(
        '/applications/apply',
        fields: fields,
        files: files,
        requiresAuth: true,
      );

      // Convert streamed response to response
      final response = await http.Response.fromStream(streamedResponse);
      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return ApplicationResponse(
          success: true,
          message:
              responseData['message'] ?? 'Application submitted successfully',
          data: responseData['data'],
        );
      } else {
        return ApplicationResponse(
          success: false,
          message: responseData['message'] ?? 'Application submission failed',
          error: responseData['error'] ?? 'Unknown error occurred',
        );
      }
    } catch (e) {
      print('❌ Application submission error: $e');
      return ApplicationResponse(
        success: false,
        message: 'Network error',
        error: e.toString(),
      );
    }
  }

  /// Get all applications for the current user
  static Future<ApplicationListResponse> getMyApplications() async {
    try {
      final token = AuthController.getToken();
      if (token == null) {
        return ApplicationListResponse(
          success: false,
          message: 'Authentication required',
          error: 'No token found',
        );
      }

      final response = await ApiService.get('/applications/my-applications');

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final applications =
            responseData['data']['applications'] as List? ?? [];
        return ApplicationListResponse(
          success: true,
          message:
              responseData['message'] ?? 'Applications fetched successfully',
          applications: applications
              .map((app) => Application.fromJson(app))
              .toList(),
        );
      } else {
        return ApplicationListResponse(
          success: false,
          message: responseData['message'] ?? 'Failed to fetch applications',
          error: responseData['error'] ?? 'Unknown error occurred',
        );
      }
    } catch (e) {
      print('❌ Get applications error: $e');
      return ApplicationListResponse(
        success: false,
        message: 'Network error',
        error: e.toString(),
      );
    }
  }

  /// Get applications for a specific job (recruiter only)
  static Future<ApplicationListResponse> getJobApplications(
    String jobId,
  ) async {
    try {
      final token = AuthController.getToken();
      if (token == null) {
        return ApplicationListResponse(
          success: false,
          message: 'Authentication required',
          error: 'No token found',
        );
      }

      final response = await ApiService.get('/applications/job/$jobId');

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final applications =
            responseData['data']['applications'] as List? ?? [];
        return ApplicationListResponse(
          success: true,
          message:
              responseData['message'] ?? 'Applications fetched successfully',
          applications: applications
              .map((app) => Application.fromJson(app))
              .toList(),
        );
      } else {
        return ApplicationListResponse(
          success: false,
          message: responseData['message'] ?? 'Failed to fetch applications',
          error: responseData['error'] ?? 'Unknown error occurred',
        );
      }
    } catch (e) {
      print('❌ Get job applications error: $e');
      return ApplicationListResponse(
        success: false,
        message: 'Network error',
        error: e.toString(),
      );
    }
  }

  /// Update application status (recruiter only)
  static Future<ApplicationResponse> updateApplicationStatus({
    required String applicationId,
    required String status,
  }) async {
    try {
      final token = AuthController.getToken();
      if (token == null) {
        return ApplicationResponse(
          success: false,
          message: 'Authentication required',
          error: 'No token found',
        );
      }

      final response = await ApiService.patch(
        '/applications/$applicationId/status',
        body: {'status': status},
      );

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApplicationResponse(
          success: true,
          message: responseData['message'] ?? 'Status updated successfully',
          data: responseData['data'],
        );
      } else {
        return ApplicationResponse(
          success: false,
          message: responseData['message'] ?? 'Failed to update status',
          error: responseData['error'] ?? 'Unknown error occurred',
        );
      }
    } catch (e) {
      print('❌ Update status error: $e');
      return ApplicationResponse(
        success: false,
        message: 'Network error',
        error: e.toString(),
      );
    }
  }

  /// Check if user has already applied for a job
  static Future<bool> hasApplied(String jobId) async {
    try {
      final applications = await getMyApplications();
      if (!applications.success) return false;

      return applications.applications.any(
        (app) => app.jobId.toString() == jobId,
      );
    } catch (e) {
      return false;
    }
  }
}

// ============================================================
// RESPONSE MODELS
// ============================================================

class ApplicationResponse {
  final bool success;
  final String message;
  final String? error;
  final Map<String, dynamic>? data;

  ApplicationResponse({
    required this.success,
    required this.message,
    this.error,
    this.data,
  });
}

class ApplicationListResponse {
  final bool success;
  final String message;
  final String? error;
  final List<Application> applications;

  ApplicationListResponse({
    required this.success,
    required this.message,
    this.error,
    this.applications = const [],
  });
}
