// lib/Jobs/model/job_post_model.dart

class JobPostModel {
  final String title;
  final String company;
  final String workplaceType; // 'On-site' | 'Remote' | 'Hybrid'
  final String location;
  final String employmentType; // 'Full-time' | 'Part-time' | ...
  final String description;
  final List<String> skills;
  final int openings;
  final double? salaryMin;
  final double? salaryMax;
  final DateTime? applicationDeadline;
  final String? externalApplyUrl;

  const JobPostModel({
    required this.title,
    required this.company,
    required this.workplaceType,
    required this.location,
    required this.employmentType,
    required this.description,
    required this.skills,
    required this.openings,
    this.salaryMin,
    this.salaryMax,
    this.applicationDeadline,
    this.externalApplyUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'company': company,
      'workplaceType': workplaceType,
      'location': location,
      'employmentType': employmentType,
      'description': description,
      'skills': skills,
      'openings': openings,
      if (salaryMin != null) 'salaryMin': salaryMin,
      if (salaryMax != null) 'salaryMax': salaryMax,
      if (applicationDeadline != null)
        'applicationDeadline': applicationDeadline!.toIso8601String(),
      if (externalApplyUrl != null && externalApplyUrl!.isNotEmpty)
        'externalApplyUrl': externalApplyUrl,
    };
  }
}
