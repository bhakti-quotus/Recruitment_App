// ============================================================
// RESPONSE MODELS
// ============================================================

import 'package:flutter/material.dart';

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

// ============================================================
// APPLICATION MODEL
// ============================================================

class Application {
  final int id;
  final int jobId;
  final int userId;
  final String name;
  final String email;
  final String phone;
  final String location;
  final String? resumeUrl;
  final String coverLetter;
  final List<Map<String, dynamic>> screeningAnswers;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? jobTitle;
  final String? jobCompany;

  Application({
    required this.id,
    required this.jobId,
    required this.userId,
    required this.name,
    required this.email,
    required this.phone,
    required this.location,
    this.resumeUrl,
    required this.coverLetter,
    this.screeningAnswers = const [],
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.jobTitle,
    this.jobCompany,
  });

  factory Application.fromJson(Map<String, dynamic> json) {
    return Application(
      id: json['id'] ?? 0,
      jobId: json['job_id'] ?? 0,
      userId: json['user_id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      location: json['location'] ?? '',
      resumeUrl: json['resume_url'],
      coverLetter: json['cover_letter'] ?? '',
      screeningAnswers: json['screening_answers'] != null
          ? List<Map<String, dynamic>>.from(json['screening_answers'])
          : [],
      status: json['status'] ?? 'pending',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : DateTime.now(),
      jobTitle: json['job_title'],
      jobCompany: json['job_company'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'job_id': jobId,
      'user_id': userId,
      'name': name,
      'email': email,
      'phone': phone,
      'location': location,
      'resume_url': resumeUrl,
      'cover_letter': coverLetter,
      'screening_answers': screeningAnswers,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'job_title': jobTitle,
      'job_company': jobCompany,
    };
  }

  // Helper properties
  bool get isPending => status == 'pending';
  bool get isReviewed => status == 'reviewed';
  bool get isShortlisted => status == 'shortlisted';
  bool get isRejected => status == 'rejected';
  bool get isHired => status == 'hired';

  String get statusDisplay {
    switch (status) {
      case 'pending':
        return 'Pending Review';
      case 'reviewed':
        return 'Under Review';
      case 'shortlisted':
        return 'Shortlisted';
      case 'rejected':
        return 'Not Selected';
      case 'hired':
        return 'Hired';
      default:
        return status;
    }
  }

  Color get statusColor {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'reviewed':
        return Colors.blue;
      case 'shortlisted':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'hired':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData get statusIcon {
    switch (status) {
      case 'pending':
        return Icons.hourglass_empty;
      case 'reviewed':
        return Icons.visibility;
      case 'shortlisted':
        return Icons.star;
      case 'rejected':
        return Icons.cancel;
      case 'hired':
        return Icons.celebration;
      default:
        return Icons.info;
    }
  }
}
