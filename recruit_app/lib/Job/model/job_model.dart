// lib/Job/model/job_model.dart

class JobModel {
  final bool? success;
  final Data? data;

  JobModel({this.success, this.data});

  factory JobModel.fromJson(Map<String, dynamic> json) {
    // If json has 'data' key, parse it as full response
    if (json.containsKey('data')) {
      return JobModel(
        success: json['success'],
        data: json['data'] != null ? Data.fromJson(json['data']) : null,
      );
    } else {
      // If json IS the data object (has 'jobs' key directly)
      return JobModel(success: true, data: Data.fromJson(json));
    }
  }

  Map<String, dynamic> toJson() {
    return {'success': success, 'data': data?.toJson()};
  }
}

class Data {
  final List<Job>? jobs;

  Data({this.jobs});

  factory Data.fromJson(Map<String, dynamic> json) {
    final jobsData = json['jobs'];
    if (jobsData != null && jobsData is List) {
      return Data(jobs: jobsData.map((j) => Job.fromJson(j)).toList());
    }
    return Data(jobs: []);
  }

  Map<String, dynamic> toJson() {
    return {'jobs': jobs?.map((j) => j.toJson()).toList()};
  }
}

class Job {
  final int? id;
  final String? title;
  final String? company;
  final String? workplaceType;
  final String? location;
  final String? employmentType;
  final String? description;
  final List<String>? skills;
  final int? openings;
  final int? salaryMin;
  final int? salaryMax;
  final DateTime? applicationDeadline;
  final String? externalApplyUrl;
  final String? status;
  final int? postedBy;
  final String? postedByRole;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Job({
    this.id,
    this.title,
    this.company,
    this.workplaceType,
    this.location,
    this.employmentType,
    this.description,
    this.skills,
    this.openings,
    this.salaryMin,
    this.salaryMax,
    this.applicationDeadline,
    this.externalApplyUrl,
    this.status,
    this.postedBy,
    this.postedByRole,
    this.createdAt,
    this.updatedAt,
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      id: json['id'],
      title: json['title'],
      company: json['company'],
      workplaceType: json['workplace_type'],
      location: json['location'],
      employmentType: json['employment_type'],
      description: json['description'],
      skills: json['skills'] != null ? List<String>.from(json['skills']) : null,
      openings: json['openings'],
      // ✅ Fixed: Handle salary as String or num
      salaryMin: _parseSalary(json['salary_min']),
      salaryMax: _parseSalary(json['salary_max']),
      applicationDeadline: json['application_deadline'] != null
          ? DateTime.parse(json['application_deadline'])
          : null,
      externalApplyUrl: json['external_apply_url'],
      status: json['status'],
      postedBy: json['posted_by'],
      postedByRole: json['posted_by_role'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  // ✅ Helper to parse salary from String or num
  static int? _parseSalary(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      try {
        return int.parse(value);
      } catch (e) {
        try {
          return double.parse(value).toInt();
        } catch (e) {
          print('⚠️ Failed to parse salary: $value');
          return null;
        }
      }
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'company': company,
      'workplace_type': workplaceType,
      'location': location,
      'employment_type': employmentType,
      'description': description,
      'skills': skills,
      'openings': openings,
      'salary_min': salaryMin,
      'salary_max': salaryMax,
      'application_deadline': applicationDeadline?.toIso8601String(),
      'external_apply_url': externalApplyUrl,
      'status': status,
      'posted_by': postedBy,
      'posted_by_role': postedByRole,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  // Helper methods for UI
  bool get hasSalary => salaryMin != null || salaryMax != null;

  String get salaryRange {
    if (salaryMin != null && salaryMax != null) {
      return '\$${_formatNumber(salaryMin!)} - \$${_formatNumber(salaryMax!)}';
    } else if (salaryMin != null) {
      return 'From \$${_formatNumber(salaryMin!)}';
    } else if (salaryMax != null) {
      return 'Up to \$${_formatNumber(salaryMax!)}';
    }
    return 'Not specified';
  }

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(0)}K';
    }
    return number.toString();
  }

  String get timeAgo {
    if (createdAt == null) return 'Recently';
    final now = DateTime.now();
    final difference = now.difference(createdAt!);
    if (difference.inDays > 30) {
      return '${difference.inDays ~/ 30} months ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} ${difference.inDays == 1 ? 'day' : 'days'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ${difference.inHours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} ${difference.inMinutes == 1 ? 'minute' : 'minutes'} ago';
    } else {
      return 'Just now';
    }
  }

  bool get isOpen => status?.toLowerCase() == 'open';
  bool get isClosed => status?.toLowerCase() == 'closed';
  bool get hasApplicationDeadline => applicationDeadline != null;
  bool get isDeadlinePassed {
    if (applicationDeadline == null) return false;
    return DateTime.now().isAfter(applicationDeadline!);
  }

  bool get hasExternalApplyUrl =>
      externalApplyUrl != null && externalApplyUrl!.isNotEmpty;
}
