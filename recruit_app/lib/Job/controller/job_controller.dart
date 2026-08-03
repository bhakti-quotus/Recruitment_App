// lib/Jobs/controller/job_controller.dart
import 'dart:convert';
import 'package:recruit_app/Job/model/job_model.dart';
import 'package:recruit_app/Job/model/job_post_model.dart';
import 'package:recruit_app/Utils/Service/api_service.dart';

/// Response wrapper for job-related API calls
class JobActionResponse {
  final bool success;
  final String message;
  final Map<String, dynamic>? data;
  final String? error;

  JobActionResponse({
    required this.success,
    required this.message,
    this.data,
    this.error,
  });
}

/// Controller for all job-related API operations
class JobController {
  // ============================================================
  // PUBLIC ENDPOINTS (No authentication required)
  // ============================================================

  /// ✅ GET /api/jobs
  /// Fetches all open jobs (public endpoint - no token required)
  ///
  /// Returns: JobModel containing list of Job objects
  /// Used in: HomeScreen - displays all available jobs
  ///
  /// Example:
  ///   final result = await JobController.fetchAllJobs();
  ///   if (result.success) {
  ///     final jobModel = JobModel.fromJson(result.data!);
  ///     final jobs = jobModel.data?.jobs ?? [];
  ///   }
  static Future<JobActionResponse> fetchAllJobs() async {
    try {
      print('🔵 [fetchAllJobs] Fetching all open jobs...');
      final response = await ApiService.get('/jobs', requiresAuth: false);
      print('🟢 [fetchAllJobs] Status: ${response.statusCode}');

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        final jobs = responseData['data']?['jobs'];
        print('🟢 [fetchAllJobs] Found ${jobs?.length ?? 0} jobs');
        return JobActionResponse(
          success: true,
          message: 'Fetched all jobs',
          data: responseData['data'], // This will be parsed into JobModel
        );
      } else {
        return JobActionResponse(
          success: false,
          message: 'Failed to load jobs',
          error: responseData['error'] ?? 'Unknown error occurred',
        );
      }
    } catch (e) {
      print('❌ [fetchAllJobs] Error: $e');
      return JobActionResponse(
        success: false,
        message: 'Network error',
        error: e.toString(),
      );
    }
  }

  /// ✅ GET /api/jobs/:id
  /// Fetches a single job by its ID (public endpoint - no token required)
  ///
  /// Parameters:
  ///   - jobId: The ID of the job to fetch
  ///
  /// Returns: Job object with complete details
  /// Used in: Job detail view when user clicks on a job
  ///
  /// Example:
  ///   final result = await JobController.fetchJobById(1);
  ///   if (result.success) {
  ///     final job = Job.fromJson(result.data!['job']);
  ///   }
  static Future<JobActionResponse> fetchJobById(int jobId) async {
    try {
      print('🔵 [fetchJobById] Fetching job ID: $jobId');
      final response = await ApiService.get(
        '/jobs/$jobId',
        requiresAuth: false,
      );
      print('🟢 [fetchJobById] Status: ${response.statusCode}');

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        return JobActionResponse(
          success: true,
          message: 'Fetched job details',
          data: responseData['data'], // Contains 'job' key
        );
      } else if (response.statusCode == 404) {
        return JobActionResponse(
          success: false,
          message: 'Job not found',
          error: responseData['error'] ?? 'Job does not exist',
        );
      } else {
        return JobActionResponse(
          success: false,
          message: 'Failed to load job',
          error: responseData['error'] ?? 'Unknown error occurred',
        );
      }
    } catch (e) {
      print('❌ [fetchJobById] Error: $e');
      return JobActionResponse(
        success: false,
        message: 'Network error',
        error: e.toString(),
      );
    }
  }

  // ============================================================
  // PROTECTED ENDPOINTS (Authentication required)
  // ============================================================

  /// ✅ GET /api/jobs/myjobs
  /// Fetches jobs posted by the currently authenticated user
  ///
  /// Requires: Valid JWT token in Authorization header
  /// Returns: JobModel containing list of Job objects posted by user
  /// Used in: ManageJobsScreen - shows jobs posted by the user
  ///
  /// Example:
  ///   final result = await JobController.fetchMyJobs();
  ///   if (result.success) {
  ///     final jobModel = JobModel.fromJson(result.data!);
  ///     final myJobs = jobModel.data?.jobs ?? [];
  ///   }
  static Future<JobActionResponse> fetchMyJobs() async {
    try {
      print('🔵 [fetchMyJobs] Fetching current user\'s jobs...');
      final response = await ApiService.get('/jobs/myjobs', requiresAuth: true);
      print('🟢 [fetchMyJobs] Status: ${response.statusCode}');

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        final jobs = responseData['data']?['jobs'];
        print(
          '🟢 [fetchMyJobs] Found ${jobs?.length ?? 0} jobs posted by user',
        );
        return JobActionResponse(
          success: true,
          message: 'Fetched your posted jobs',
          data: responseData['data'],
        );
      } else if (response.statusCode == 401) {
        return JobActionResponse(
          success: false,
          message: 'Authentication required',
          error: responseData['error'] ?? 'Please login to view your jobs',
        );
      } else {
        return JobActionResponse(
          success: false,
          message: 'Failed to load your jobs',
          error: responseData['error'] ?? 'Unknown error occurred',
        );
      }
    } catch (e) {
      print('❌ [fetchMyJobs] Error: $e');
      return JobActionResponse(
        success: false,
        message: 'Network error',
        error: e.toString(),
      );
    }
  }

  /// ✅ POST /api/jobs
  /// Creates a new job posting (Recruiter/Admin only)
  ///
  /// Requires: Valid JWT token + User role must be recruiter/hiring_manager/admin/management
  ///
  /// Parameters:
  ///   - job: JobPostModel containing all job details (used for creating)
  ///
  /// Returns: The created job as Job object with all details including ID and timestamps
  /// Used in: PostJobScreen - when user submits the job posting form
  ///
  /// Example:
  ///   final jobPost = JobPostModel(
  ///     title: 'Flutter Developer',
  ///     company: 'Tech Corp',
  ///     // ... other fields
  ///   );
  ///   final result = await JobController.createJob(jobPost);
  ///   if (result.success) {
  ///     final createdJob = Job.fromJson(result.data!['job']);
  ///   }
  static Future<JobActionResponse> createJob(JobPostModel job) async {
    try {
      print('🔵 [createJob] Creating new job: ${job.title}');
      print('  - Company: ${job.company}');
      print('  - Location: ${job.location}');

      final response = await ApiService.post(
        '/jobs',
        body: job.toJson(), // JobPostModel converts to JSON
        requiresAuth: true,
      );

      print('🟢 [createJob] Status: ${response.statusCode}');
      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 201) {
        print(
          '✅ [createJob] Job created successfully: ${responseData['data']?['job']?['id']}',
        );
        return JobActionResponse(
          success: true,
          message: responseData['message'] ?? 'Job posted successfully',
          data: responseData['data'], // Contains 'job' key with Job data
        );
      } else if (response.statusCode == 400) {
        return JobActionResponse(
          success: false,
          message: 'Validation error',
          error: responseData['error'] ?? 'Please check all required fields',
        );
      } else if (response.statusCode == 401) {
        return JobActionResponse(
          success: false,
          message: 'Authentication required',
          error: responseData['error'] ?? 'Please login to post a job',
        );
      } else if (response.statusCode == 403) {
        return JobActionResponse(
          success: false,
          message: 'Permission denied',
          error:
              responseData['error'] ??
              'You do not have permission to post jobs',
        );
      } else {
        return JobActionResponse(
          success: false,
          message: 'Failed to post job',
          error: responseData['error'] ?? 'Unknown error occurred',
        );
      }
    } catch (e) {
      print('❌ [createJob] Error: $e');
      return JobActionResponse(
        success: false,
        message: 'Network error',
        error: e.toString(),
      );
    }
  }

  // ============================================================
  // HELPER METHODS - Model Conversion
  // ============================================================

  /// Helper to convert API response to JobModel
  ///
  /// Use this when you have a successful response and want to get
  /// strongly typed Job objects
  static JobModel parseJobResponse(Map<String, dynamic> data) {
    return JobModel.fromJson(data);
  }

  /// Helper to convert API response to a single Job
  static Job parseSingleJobResponse(Map<String, dynamic> data) {
    return Job.fromJson(data['job']);
  }

  /// Helper to get list of jobs from JobModel
  static List<Job> getJobsFromModel(JobModel model) {
    return model.data?.jobs ?? [];
  }

  // lib/Job/controller/job_controller.dart

  static Future<JobActionResponse> fetchJobsWithFilters(
    Map<String, String> filters,
  ) async {
    try {
      print('🔵 [fetchJobsWithFilters] Fetching jobs with filters: $filters');

      // Build query string
      final queryParams = filters.entries
          .where((e) => e.value.isNotEmpty)
          .map(
            (e) =>
                '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}',
          )
          .join('&');

      final url = queryParams.isNotEmpty ? '/jobs?$queryParams' : '/jobs';
      print('  - URL: $url');

      final response = await ApiService.get(url, requiresAuth: false);
      print('🟢 [fetchJobsWithFilters] Status: ${response.statusCode}');

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        final jobs = responseData['data']?['jobs'];
        print(
          '🟢 [fetchJobsWithFilters] Found ${jobs?.length ?? 0} filtered jobs',
        );
        return JobActionResponse(
          success: true,
          message: 'Fetched filtered jobs',
          data: responseData['data'],
        );
      } else {
        return JobActionResponse(
          success: false,
          message: 'Failed to load jobs',
          error: responseData['error'] ?? 'Unknown error occurred',
        );
      }
    } catch (e) {
      print('❌ [fetchJobsWithFilters] Error: $e');
      return JobActionResponse(
        success: false,
        message: 'Network error',
        error: e.toString(),
      );
    }
  }
  // ============================================================
  // FUTURE ENDPOINTS (To be implemented)
  // ============================================================

  /// 🚧 PUT /api/jobs/:id
  /// Updates an existing job posting
  ///
  /// TODO: Implement when needed
  /// Requires: Valid JWT token + Job owner or Admin
  ///
  /// Parameters:
  ///   - jobId: ID of job to update
  ///   - job: JobPostModel with updated fields
  // static Future<JobActionResponse> updateJob(int jobId, JobPostModel job) async {
  //   // Implementation here
  // }

  /// 🚧 DELETE /api/jobs/:id
  /// Deletes a job posting
  ///
  /// TODO: Implement when needed
  /// Requires: Valid JWT token + Job owner or Admin
  ///
  /// Parameters:
  ///   - jobId: ID of job to delete
  // static Future<JobActionResponse> deleteJob(int jobId) async {
  //   // Implementation here
  // }

  /// 🚧 POST /api/jobs/:id/apply
  /// Applies for a job
  ///
  /// TODO: Implement when needed
  /// Requires: Valid JWT token + Candidate role
  ///
  /// Parameters:
  ///   - jobId: ID of job to apply for
  // static Future<JobActionResponse> applyForJob(int jobId) async {
  //   // Implementation here
  // }

  /// 🚧 POST /api/jobs/:id/save
  /// Saves a job to user's saved list
  ///
  /// TODO: Implement when needed
  /// Requires: Valid JWT token
  ///
  /// Parameters:
  ///   - jobId: ID of job to save
  // static Future<JobActionResponse> saveJob(int jobId) async {
  //   // Implementation here
  // }
}
